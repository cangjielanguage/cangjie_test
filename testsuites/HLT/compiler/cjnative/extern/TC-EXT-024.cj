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
// ASSERT: scan interp:via-fromExtern
// ASSERT: scan multi:mu x;iu;
// ASSERT: scan genhost:GenHRT.memberAccess;

// TC-EXT-024: string interpolation goes through fromExtern, multiple
// assignment lowers one update per dynamic element, and a generic-class
// field dispatches after instantiation
// Spec: TP 3.5 (interpolation paragraph, multiple assignment row, dynamic
//   operations in generic classes); s_matrix X-002/S-013.
// Intent: three independent forms trace/print their markers. Failure
//   signal: a missing interpolation route, a missing update, or a wrong
//   runtime dispatch.
var gTrace: String = ""

class GenHRT <: ForeignRuntime<GenHRT> {
    public static func memberAccess(e: Extern<GenHRT>, field: String): Extern<GenHRT> {
        gTrace += "GenHRT.memberAccess;"
        Extern<GenHRT>("via-fromExtern")
    }
    public static func indexedAccess(e: Extern<GenHRT>, i: Any): Extern<GenHRT> { Extern<GenHRT>(0) }
    public static func memberUpdate(e: Extern<GenHRT>, f: String, v: Any): Unit {
        gTrace += "mu " + f + ";"
    }
    public static func indexedUpdate(e: Extern<GenHRT>, i: Any, v: Any): Unit {
        gTrace += "iu;"
    }
    public static func functionCall(e: Extern<GenHRT>, args: Array<Any>): Extern<GenHRT> { Extern<GenHRT>(0) }
    public static func fromExtern<R>(h: Extern<GenHRT>): R { (Extern.getPayload(h) as R).getOrThrow() }
    public static func toExtern<R>(v: R): Extern<GenHRT> { Extern<GenHRT>(v) }
}

class GBox<T> where T <: ForeignRuntime<T> {
    var slot: Extern<T>
    init(s: Extern<T>) {
        slot = s
    }
    func read(): Unit {
        let _ = slot.f
    }
}

main(): Int64 {
    let e = GenHRT.toExtern<Int64>(0)
    gTrace = "interp:"
    println("interp:${GenHRT.fromExtern<String>(e.f)}")
    println("interp-done")
    gTrace = "multi:"
    var y = 0
    (e.x, e[0], y) = (1, "a", 2)
    println(gTrace)
    let b = GBox(GenHRT.toExtern<Int64>(1))
    gTrace = "genhost:"
    b.read()
    println(gTrace)
    0
}
