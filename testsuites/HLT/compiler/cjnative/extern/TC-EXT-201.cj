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
// ASSERT: scan-3 conv;
// ASSERT: scan explicit-only=0

// TC-EXT-201: a default parameter value converts once per call that uses
// it, and an explicit argument skips the default conversion entirely
// Spec: TP 3.3 default-parameter row; ARCH 3.2.1 default parameter context.
// Intent: two g() calls trace two conv markers (the default 11 converts per
//   call); one g(e) call with an explicit Extern argument adds none and
//   prints explicit-only=1. Failure signal: a default conversion at
//   declaration time or one on the explicit-argument call.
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
        println("conv;")
        Extern<CountRT>(v)
    }
}

func g(p!: Extern<CountRT> = 11): Int64 {
    0
}

main(): Int64 {
    g()
    g()
    println("default-two=${gConvs}")
    let e = CountRT.toExtern<Int64>(0)
    gTrace = "explicit:"
    let n = gConvs
    g(p: e)
    println("explicit-only=${gConvs - n}")
    0
}
