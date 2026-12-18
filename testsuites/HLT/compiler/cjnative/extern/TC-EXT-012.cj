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
// ASSERT: scan abs:AbstractRT.memberAccess;
// ASSERT: scan sealed:SealedRT.memberAccess;

// TC-EXT-012: abstract and sealed-abstract class runtimes dispatch their
// dynamic operations to the canonical implementations
// Spec: TP 3.2 bullet 1 ("a class (including open, abstract and sealed
//   abstract classes)"); s_matrix S-009.
// Intent: receivers of abstract and sealed-abstract runtime types each trace
//   their own memberAccess marker. Failure signal: a missing dispatch.
var gTrace: String = ""

abstract class AbstractRT <: ForeignRuntime<AbstractRT> {
    public static func memberAccess(e: Extern<AbstractRT>, field: String): Extern<AbstractRT> {
        gTrace += "AbstractRT.memberAccess;"
        Extern<AbstractRT>(0)
    }
    public static func indexedAccess(e: Extern<AbstractRT>, i: Any): Extern<AbstractRT> { Extern<AbstractRT>(0) }
    public static func memberUpdate(e: Extern<AbstractRT>, f: String, v: Any): Unit { }
    public static func indexedUpdate(e: Extern<AbstractRT>, i: Any, v: Any): Unit { }
    public static func functionCall(e: Extern<AbstractRT>, args: Array<Any>): Extern<AbstractRT> { Extern<AbstractRT>(0) }
    public static func fromExtern<R>(h: Extern<AbstractRT>): R { (Extern.getPayload(h) as R).getOrThrow() }
    public static func toExtern<R>(v: R): Extern<AbstractRT> { Extern<AbstractRT>(v) }
}

sealed abstract class SealedRT <: ForeignRuntime<SealedRT> {
    public static func memberAccess(e: Extern<SealedRT>, field: String): Extern<SealedRT> {
        gTrace += "SealedRT.memberAccess;"
        Extern<SealedRT>(0)
    }
    public static func indexedAccess(e: Extern<SealedRT>, i: Any): Extern<SealedRT> { Extern<SealedRT>(0) }
    public static func memberUpdate(e: Extern<SealedRT>, f: String, v: Any): Unit { }
    public static func indexedUpdate(e: Extern<SealedRT>, i: Any, v: Any): Unit { }
    public static func functionCall(e: Extern<SealedRT>, args: Array<Any>): Extern<SealedRT> { Extern<SealedRT>(0) }
    public static func fromExtern<R>(h: Extern<SealedRT>): R { (Extern.getPayload(h) as R).getOrThrow() }
    public static func toExtern<R>(v: R): Extern<SealedRT> { Extern<SealedRT>(v) }
}

main(): Int64 {
    let a = AbstractRT.toExtern<Int64>(0)
    gTrace = "abs:"
    let _ = a.f
    println(gTrace)
    let s = SealedRT.toExtern<Int64>(0)
    gTrace = "sealed:"
    let _ = s.f
    println(gTrace)
    0
}
