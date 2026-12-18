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
// ASSERT: scan opt-trail:13
// ASSERT: scan deep-trail:104
// ASSERT: scan deep-trail-unann:104
// ASSERT: scan bare-trail:1

// TC-EXT-033: the trailing-OPTIONAL-lambda feature (?F/??F last
// parameters, one Some per Option layer) composes with Extern-typed lambda
// parameters and Extern operations in the lambda body
// Spec: TP 3.8 ("Lambdas passed for parameters of function types with
//   Extern<T> parameters must have annotated parameters of type Extern<T>,
//   or no annotation") + the trailing-optional-lambda wrapping rules;
//   s_matrix S-073 + the v105.1 Some-wrap contract.
// Intent: (a) g1 { e: Extern<RT> => ... } wraps ONE Some and the body's
//   dynamic ops dispatch (13); (b) g2 { ... } wraps TWO layers (104);
//   (c) the UNANNOTATED parameter variant behaves identically (104);
//   (d) a bare Extern value takes a trailing lambda as a dynamic call (1).
//   Failure signal: a missing wrap, an inference failure, or a lost
//   dispatch.
var gTrace: String = ""

class RT <: ForeignRuntime<RT> {
    public static func memberAccess(e: Extern<RT>, field: String): Extern<RT> {
        gTrace += "ma " + field + ";"
        Extern<RT>(field.size)
    }
    public static func indexedAccess(e: Extern<RT>, i: Any): Extern<RT> { Extern<RT>(0) }
    public static func memberUpdate(e: Extern<RT>, f: String, v: Any): Unit { }
    public static func indexedUpdate(e: Extern<RT>, i: Any, v: Any): Unit { }
    public static func functionCall(e: Extern<RT>, args: Array<Any>): Extern<RT> { Extern<RT>(args.size) }
    public static func fromExtern<R>(h: Extern<RT>): R { (Extern.getPayload(h) as R).getOrThrow() }
    public static func toExtern<R>(v: R): Extern<RT> { Extern<RT>(v) }
}

func g1(cb: ?(Extern<RT>) -> Int64): Int64 {
    match (cb) {
        case Some(f) => f(RT.toExtern<Int64>(3))
        case None => -1
    }
}

func g2(cb: ??(Extern<RT>) -> Int64): Int64 {
    match (cb) {
        case Some(Some(f)) => f(RT.toExtern<Int64>(4))
        case _ => -2
    }
}

main(): Int64 {
    let r1 = g1 { e: Extern<RT> => RT.fromExtern<Int64>(e) + 10 }
    println("opt-trail:${r1}")
    let r2 = g2 { e: Extern<RT> => RT.fromExtern<Int64>(e) + 100 }
    println("deep-trail:${r2}")
    let r2b = g2 { e => RT.fromExtern<Int64>(e) + 100 }
    println("deep-trail-unann:${r2b}")
    let e = RT.toExtern<Int64>(0)
    let r3 = e { x: Extern<RT> => x.f }
    println("bare-trail:${RT.fromExtern<Int64>(r3)}")
    0
}
