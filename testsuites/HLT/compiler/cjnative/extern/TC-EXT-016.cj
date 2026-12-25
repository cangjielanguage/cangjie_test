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
// ASSERT: scan-5 conv;
// ASSERT: scan exotic-done

// TC-EXT-016: typed lambdas, the unit value, class instances, and Option
// values all convert where Extern is expected
// Spec: TP 3.3 ("Literals, variables, (), typed lambdas, class and struct
//   instances, and Option values can all be converted"); s_matrix S-017.
// Intent: five conversions -- a typed lambda, the unit value, a class
//   instance, an Option value, and a struct instance -- each lower to one
//   toExtern. Failure signal: a missing or doubled conversion.
var gConvs: Int64 = 0

class ClsVal {
    public var n: Int64 = 1
}

struct StrVal {
    public var n: Int64 = 2
}

class ExRT <: ForeignRuntime<ExRT> {
    public static func memberAccess(e: Extern<ExRT>, field: String): Extern<ExRT> { Extern<ExRT>(0) }
    public static func indexedAccess(e: Extern<ExRT>, i: Any): Extern<ExRT> { Extern<ExRT>(0) }
    public static func memberUpdate(e: Extern<ExRT>, f: String, v: Any): Unit { }
    public static func indexedUpdate(e: Extern<ExRT>, i: Any, v: Any): Unit { }
    public static func functionCall(e: Extern<ExRT>, args: Array<Any>): Extern<ExRT> { Extern<ExRT>(0) }
    public static func fromExtern<R>(h: Extern<ExRT>): R { (Extern.getPayload(h) as R).getOrThrow() }
    public static func toExtern<R>(v: R): Extern<ExRT> {
        gConvs += 1
        println("conv;")
        Extern<ExRT>(v)
    }
}

func lambdaSink(p: Extern<ExRT>): Int64 {
    0
}

main(): Int64 {
    let c = ClsVal()
    let s = StrVal()
    let r1 = lambdaSink({ n: Int64 => n })
    let e1: Extern<ExRT> = ()
    let e2: Extern<ExRT> = c
    let e3: Extern<ExRT> = s
    let e4: Extern<ExRT> = Some(9)
    println("exotic-done:${gConvs}")
    0
}
