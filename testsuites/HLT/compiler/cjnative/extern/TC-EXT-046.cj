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
// ASSERT: scan ctor:ma f;
// ASSERT: scan prop:ma f;
// ASSERT: scan prop-val=41

// TC-EXT-046: dynamic operations inside constructor bodies and property
// getters dispatch to the runtime exactly like plain-function bodies
// Spec: TP 3.5 ("Exercise dynamic operations in generic functions, methods,
//   properties, constructors ..."); s_matrix X-001 adjacent.
// Intent: a constructor body's dynamic member access and a property getter's
//   dynamic member access both trace their runtime calls; the property
//   returns the converted value (41). Failure signal: a missing dispatch or
//   a compile-time rejection of the host shapes.
var gTrace: String = ""

class PrRT <: ForeignRuntime<PrRT> {
    public static func memberAccess(e: Extern<PrRT>, field: String): Extern<PrRT> {
        gTrace += "ma " + field + ";"
        Extern<PrRT>(41)
    }
    public static func indexedAccess(e: Extern<PrRT>, i: Any): Extern<PrRT> { Extern<PrRT>(0) }
    public static func memberUpdate(e: Extern<PrRT>, f: String, v: Any): Unit { }
    public static func indexedUpdate(e: Extern<PrRT>, i: Any, v: Any): Unit { }
    public static func functionCall(e: Extern<PrRT>, args: Array<Any>): Extern<PrRT> { Extern<PrRT>(0) }
    public static func fromExtern<R>(h: Extern<PrRT>): R { (Extern.getPayload(h) as R).getOrThrow() }
    public static func toExtern<R>(v: R): Extern<PrRT> { Extern<PrRT>(v) }
}

class Host {
    let handle: Extern<PrRT>
    prop val: Int64 {
        get() {
            let x = handle.f
            return PrRT.fromExtern<Int64>(x)
        }
    }
    init(h: Extern<PrRT>) {
        handle = h
        let _ = h.f
        gTrace += "ctor-done;"
    }
}

main(): Int64 {
    let h = PrRT.toExtern<Int64>(0)
    let obj = Host(h)
    println("ctor:" + gTrace)
    println("prop:" + gTrace)
    println("prop-val=${obj.val}")
    0
}
