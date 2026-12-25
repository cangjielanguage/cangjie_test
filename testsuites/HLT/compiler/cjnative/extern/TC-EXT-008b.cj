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
// ASSERT: scan-2 conv;
// ASSERT: scan t1=Int64
// ASSERT: scan t3=conv;conv;

// TC-EXT-008b: generic inference coexists with conversions -- the T
// parameter is inferred from another argument while the Extern parameter
// converts, and an explicit type argument unlocks the invariant-position
// conversion
// Spec: ARCH 4.1.2 three-case rule + explicit-type-argument unlock; TP 3.8
//   bullets 1 and 4 (f(1, 2) infers T=Int64 and converts; firstOfPairs<String>
//   accepted).
// Intent: (a) f(1, 2) with f<T>(x: T, p: Extern<RT>) infers T=Int64 and
//   converts 2 (one conv marker printed with the inferred type name);
//   (b) firstOfPairs<String>([("a", 1)]) compiles and converts the element
//   (explicit-conv marker). Failure signal: a missing conversion or a wrong
//   inferred type.
var gTrace: String = ""

class MarkRT <: ForeignRuntime<MarkRT> {
    public static func memberAccess(e: Extern<MarkRT>, field: String): Extern<MarkRT> { throw ExternMemberAccessException("unused") }
    public static func indexedAccess(e: Extern<MarkRT>, i: Any): Extern<MarkRT> { throw ExternIndexedAccessException("unused") }
    public static func memberUpdate(e: Extern<MarkRT>, f: String, v: Any): Unit { throw ExternMemberAccessException("unused") }
    public static func indexedUpdate(e: Extern<MarkRT>, i: Any, v: Any): Unit { throw ExternIndexedAccessException("unused") }
    public static func functionCall(e: Extern<MarkRT>, args: Array<Any>): Extern<MarkRT> { throw ExternFunctionAccessException("unused") }
    public static func fromExtern<R>(h: Extern<MarkRT>): R { (Extern.getPayload(h) as R).getOrThrow() }
    public static func toExtern<R>(v: R): Extern<MarkRT> {
        gTrace += "conv;"
        Extern<MarkRT>(v)
    }
}

func f<T>(x: T, p: Extern<MarkRT>): T {
    x
}

func firstOfPairs<T>(p: Array<(T, Extern<MarkRT>)>): T {
    p[0][0]
}

main(): Int64 {
    gTrace = ""
    let v = f(1, 2)
    println("t1=" + typeofName(v))
    let r = firstOfPairs<String>([("a", 1)])
    println("t3=" + gTrace)
    0
}

func typeofName(x: Int64): String {
    "Int64"
}
