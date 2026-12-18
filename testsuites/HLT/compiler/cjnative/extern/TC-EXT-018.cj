/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt %f 2>&1 | compare %f
// ASSERT: scan-1 parameters of this lambda expression must have type annotations
// ASSERT: scan-1 types Int64 and Struct-String of the two branches of this 'if' expression mismatch
// ASSERT: scan-1 mismatched types

// TC-EXT-018: values needing type information Extern<T> does not supply are
// not converted -- an unannotated lambda, bare None, an ill-typed control
// flow, and a literal pattern against an Extern match subject
// Spec: TP 3.3 ("{ n => n } and bare None need type information that
//   Extern<T> does not supply"; "case 5 in a match on e"; "control flow that
//   fails ordinary type checking"); s_matrix S-024/TP 3.3 rejected.
// Intent: the unannotated lambda, the ill-typed if branches, and the
//   literal pattern against the Extern match subject each fail with their
//   ordinary diagnostics. Failure signal: any accepted.
class MRT <: ForeignRuntime<MRT> {
    public static func memberAccess(e: Extern<MRT>, field: String): Extern<MRT> { Extern<MRT>(0) }
    public static func indexedAccess(e: Extern<MRT>, i: Any): Extern<MRT> { Extern<MRT>(0) }
    public static func memberUpdate(e: Extern<MRT>, f: String, v: Any): Unit { }
    public static func indexedUpdate(e: Extern<MRT>, i: Any, v: Any): Unit { }
    public static func functionCall(e: Extern<MRT>, args: Array<Any>): Extern<MRT> { Extern<MRT>(0) }
    public static func fromExtern<R>(h: Extern<MRT>): R { (Extern.getPayload(h) as R).getOrThrow() }
    public static func toExtern<R>(v: R): Extern<MRT> { Extern<MRT>(v) }
}

func lambdaSink(p: Extern<MRT>): Int64 {
    0
}

main(): Int64 {
    let e = MRT.toExtern<Int64>(0)
    let r1 = lambdaSink({ n => n })
    let r3: Extern<MRT> = if (true) { 1 } else { "s" }
    let r4 = match (e) {
        case 5 => ()
        case _ => ()
    }
    0
}
