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
// ASSERT: scan some:conv;
// ASSERT: scan box:convs=2
// ASSERT: scan boxcheck

// TC-EXT-203: Some<Extern<RT>>(1) supplies the Extern parameter and
// converts 1; an existing Extern value boxes into ?Extern<RT> by the usual
// Option rules WITHOUT a conversion
// Spec: ARCH 3.2.1 examples so/eo; TP 3.3 Option paragraph; s_matrix
//   S-027/S-028.
// Intent: some: the Some(...) argument converts exactly once (segment
//   trace); box: re-boxing the existing value leaves the counter unchanged
//   (box:convs=2 -- the baseline conversion only). Failure signal: a
//   conversion on the boxing path or a missing Some conversion.
var gTrace: String = ""
var gConvs: Int64 = 0

class CountRT <: ForeignRuntime<CountRT> {
    public static func memberAccess(e: Extern<CountRT>, field: String): Extern<CountRT> { Extern<CountRT>(0) }
    public static func indexedAccess(e: Extern<CountRT>, i: Any): Extern<CountRT> { Extern<CountRT>(0) }
    public static func memberUpdate(e: Extern<CountRT>, f: String, v: Any): Unit { }
    public static func indexedUpdate(e: Extern<CountRT>, i: Any, v: Any): Unit { }
    public static func functionCall(e: Extern<CountRT>, args: Array<Any>): Extern<CountRT> { Extern<CountRT>(0) }
    public static func fromExtern<R>(h: Extern<CountRT>): R { (Extern.getPayload(h) as R).getOrThrow() }
    public static func toExtern<R>(v: R): Extern<CountRT> {
        gConvs += 1
        gTrace += "conv;"
        Extern<CountRT>(v)
    }
}

func someParam(p: Extern<CountRT>): Int64 {
    0
}

main(): Int64 {
    let e = CountRT.toExtern<Int64>(0)
    gTrace = "some:"
    let r = someParam(Some(1))
    println(gTrace)
    gTrace = "box:"
    let boxed: ?Extern<CountRT> = e
    println("box:convs=${gConvs}")
    let _ = boxed
    println("boxcheck")
    0
}
