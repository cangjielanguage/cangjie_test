/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC: %compiler %cmp_opt %f -o %output
// RUN-EXEC-PIPE: %run %run_opt %output %run_args | compare %f
// ASSERT: scan-1 alias-ok

// TC-EXT-804b: a type alias of Extern is legal and usable in every
// position the original type is
// Spec: TP 3.9 "Type aliases of Extern are allowed"; s_matrix S-075/X-008.
// Intent: type FV = Extern<RT>; an FV-annotated value converts, chains, and
//   reads (alias-ok printed once). Failure signal: any rejection of the
//   alias spelling.
class ART <: ForeignRuntime<ART> {
    public static func memberAccess(e: Extern<ART>, field: String): Extern<ART> { Extern<ART>(0) }
    public static func indexedAccess(e: Extern<ART>, i: Any): Extern<ART> { Extern<ART>(0) }
    public static func memberUpdate(e: Extern<ART>, f: String, v: Any): Unit { }
    public static func indexedUpdate(e: Extern<ART>, i: Any, v: Any): Unit { }
    public static func functionCall(e: Extern<ART>, args: Array<Any>): Extern<ART> { Extern<ART>(0) }
    public static func fromExtern<R>(h: Extern<ART>): R { (Extern.getPayload(h) as R).getOrThrow() }
    public static func toExtern<R>(v: R): Extern<ART> { Extern<ART>(v) }
}

type FV = Extern<ART>

main(): Int64 {
    let a: FV = 1
    let _ = a.g.h
    println("alias-ok")
    0
}
