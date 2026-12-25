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
// ASSERT: scan sub2:ia;ia;
// ASSERT: scan sub3:ia;
// ASSERT: scan nestupd:ma f;ma g;iu;
// ASSERT: scan pipe0:fc;
// ASSERT: scan eqop:ma ==;fc;
// ASSERT: scan powop:ma **;fc;
// ASSERT: scan notop:ma !;fc;

// TC-EXT-023: two-segment subscripts, single tuple indices, nested
// updates, the bare pipeline into a callable value, and the equality/power/
// not operator members all lower per the desugaring table
// Spec: TP 3.5 rows 2-7; ARCH 3.2.2 example 5; ARCH 4.1.3 operators.
// Intent: each form traces its exact marker sequence; the bare pipeline
//   v |> e calls functionCall directly (IsExternValue keeps e un-rewritten
//   as e.()). Failure signal: a wrong marker or an e.() rewrite.
var gTrace: String = ""

class S2RT <: ForeignRuntime<S2RT> {
    public static func memberAccess(e: Extern<S2RT>, field: String): Extern<S2RT> {
        gTrace += "ma " + field + ";"
        Extern<S2RT>(0)
    }
    public static func indexedAccess(e: Extern<S2RT>, i: Any): Extern<S2RT> {
        gTrace += "ia;"
        Extern<S2RT>(0)
    }
    public static func memberUpdate(e: Extern<S2RT>, f: String, v: Any): Unit {
        gTrace += "mu " + f + ";"
    }
    public static func indexedUpdate(e: Extern<S2RT>, i: Any, v: Any): Unit {
        gTrace += "iu;"
    }
    public static func functionCall(e: Extern<S2RT>, args: Array<Any>): Extern<S2RT> {
        gTrace += "fc;"
        Extern<S2RT>(0)
    }
    public static func fromExtern<R>(h: Extern<S2RT>): R { (Extern.getPayload(h) as R).getOrThrow() }
    public static func toExtern<R>(v: R): Extern<S2RT> { Extern<S2RT>(v) }
}

main(): Int64 {
    let e = S2RT.toExtern<Int64>(0)
    gTrace = "sub2:"
    let _ = e[0]["k"]
    println(gTrace)
    gTrace = "sub3:"
    let _ = e[(0, "k")]
    println(gTrace)
    gTrace = "nestupd:"
    e.f.g[0] = 1
    println(gTrace)
    gTrace = "pipe0:"
    let _ = 5 |> e
    println(gTrace)
    gTrace = "eqop:"
    let _ = e == e
    println(gTrace)
    gTrace = "powop:"
    let _ = e ** 2
    println(gTrace)
    gTrace = "notop:"
    let _ = !e
    println(gTrace)
    0
}
