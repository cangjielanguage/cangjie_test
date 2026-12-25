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
// ASSERT: scan genfn:GenLogRT.memberAccess;
// ASSERT: scan gencls:GenLogRT.memberAccess;
// ASSERT: scan GenLogRT.memberUpdate;

// TC-EXT-014: the runtime may be a generic type parameter T <:
// ForeignRuntime<T> -- in generic functions AND in generic classes with
// fields of type Extern<T>; both dispatch to the concrete runtime
// Spec: TP 3.2 bullet 6; s_matrix S-013.
// Intent: (a) a generic function body performing e.g on Extern<T> dispatches
//   to GenLogRT; (b) a generic class holding an Extern<T> field dispatches
//   both its read and update to GenLogRT. Failure signal: a missing
//   dispatch after instantiation.
var gTrace: String = ""

class GenLogRT <: ForeignRuntime<GenLogRT> {
    public static func memberAccess(e: Extern<GenLogRT>, field: String): Extern<GenLogRT> {
        gTrace += "GenLogRT.memberAccess;"
        Extern<GenLogRT>(0)
    }
    public static func indexedAccess(e: Extern<GenLogRT>, i: Any): Extern<GenLogRT> { Extern<GenLogRT>(0) }
    public static func memberUpdate(e: Extern<GenLogRT>, f: String, v: Any): Unit {
        gTrace += "GenLogRT.memberUpdate;"
    }
    public static func indexedUpdate(e: Extern<GenLogRT>, i: Any, v: Any): Unit { }
    public static func functionCall(e: Extern<GenLogRT>, args: Array<Any>): Extern<GenLogRT> { Extern<GenLogRT>(0) }
    public static func fromExtern<R>(h: Extern<GenLogRT>): R { (Extern.getPayload(h) as R).getOrThrow() }
    public static func toExtern<R>(v: R): Extern<GenLogRT> { Extern<GenLogRT>(v) }
}

func genUse<T>(e: Extern<T>): Extern<T> where T <: ForeignRuntime<T> {
    let _ = e.f
    e
}

class GenBox<T> where T <: ForeignRuntime<T> {
    var slot: Extern<T>
    init(s: Extern<T>) {
        slot = s
    }
    func touch(): Unit {
        let _ = slot.f
        slot.f = 1
    }
}

main(): Int64 {
    let e = GenLogRT.toExtern<Int64>(0)
    gTrace = "genfn:"
    let _ = genUse(e)
    println(gTrace)
    let b = GenBox(GenLogRT.toExtern<Int64>(1))
    gTrace = "gencls:"
    b.touch()
    println(gTrace)
    0
}
