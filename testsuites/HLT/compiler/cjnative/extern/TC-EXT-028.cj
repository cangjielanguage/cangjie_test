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
// ASSERT: scan infer-done:5
// ASSERT: scan infer-done

// TC-EXT-028: the R-inference family -- an Extern argument determines R,
// a non-extern argument leaves R unconstrained for another parameter to
// supply, an Array<Extern<RT>> literal converts its elements, a
// cross-runtime value converts without disturbing inference, and lambdas
// passed for Extern-parameter function types annotate their parameters
// Spec: TP 3.8 bullets 1-2 and 5; ARCH 4.1.2 three-case rule; s_matrix
//   S-065/S-066/S-069/S-070/S-073.
// Intent: four conversions across the four shapes, all compiling.
//   Failure signal: an inference failure or a missing conversion.
var gConvs: Int64 = 0

class IRT2 <: ForeignRuntime<IRT2> {
    public static func memberAccess(e: Extern<IRT2>, field: String): Extern<IRT2> { Extern<IRT2>(0) }
    public static func indexedAccess(e: Extern<IRT2>, i: Any): Extern<IRT2> { Extern<IRT2>(0) }
    public static func memberUpdate(e: Extern<IRT2>, f: String, v: Any): Unit { }
    public static func indexedUpdate(e: Extern<IRT2>, i: Any, v: Any): Unit { }
    public static func functionCall(e: Extern<IRT2>, args: Array<Any>): Extern<IRT2> { Extern<IRT2>(0) }
    public static func fromExtern<R>(h: Extern<IRT2>): R { (Extern.getPayload(h) as R).getOrThrow() }
    public static func toExtern<R>(v: R): Extern<IRT2> {
        gConvs += 1
        Extern<IRT2>(v)
    }
}

class XRT <: ForeignRuntime<XRT> {
    public static func memberAccess(e: Extern<XRT>, field: String): Extern<XRT> { Extern<XRT>(0) }
    public static func indexedAccess(e: Extern<XRT>, i: Any): Extern<XRT> { Extern<XRT>(0) }
    public static func memberUpdate(e: Extern<XRT>, f: String, v: Any): Unit { }
    public static func indexedUpdate(e: Extern<XRT>, i: Any, v: Any): Unit { }
    public static func functionCall(e: Extern<XRT>, args: Array<Any>): Extern<XRT> { Extern<XRT>(0) }
    public static func fromExtern<R>(h: Extern<XRT>): R { (Extern.getPayload(h) as R).getOrThrow() }
    public static func toExtern<R>(v: R): Extern<XRT> { Extern<XRT>(v) }
}

func g<R>(runtime: R, p: Extern<R>): Int64 where R <: ForeignRuntime<R> {
    0
}

func arrParam(p: Array<Extern<IRT2>>): Int64 {
    0
}

func crossParam(p: Extern<IRT2>, x: Int64): Int64 {
    0
}

func cbSink(cb: (Extern<IRT2>) -> Int64): Int64 {
    0
}

main(): Int64 {
    let e = IRT2.toExtern<Int64>(0)
    let r1 = g(IRT2(), 1)
    let r3 = arrParam([1, 2])
    let xr = XRT.toExtern<Int64>(0)
    let r4 = crossParam(xr, 0)
    let r5 = cbSink({ p: Extern<IRT2> => 0 })
    println("infer-done:${gConvs}")
    0
}
