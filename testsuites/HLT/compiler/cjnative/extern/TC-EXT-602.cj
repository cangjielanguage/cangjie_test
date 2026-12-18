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
// ASSERT: scan-1 conv;
// ASSERT: scan unlocked:a

// TC-EXT-602: with explicit type arguments the invariant-position
// conversion is accepted and the literal element converts
// Spec: ARCH 4.1.2 firstOfPairs<String>([("a", 1)]) accepted; TP 3.8;
//   s_matrix S-068 positive side.
// Intent: firstOfPairs<String>([("a", 1)]) compiles, converts exactly one
//   element, and returns "a" (printed). Failure signal: zero conversions or
//   a wrong result.
var gTrace: String = ""

class MarkRT <: ForeignRuntime<MarkRT> {
    public static func memberAccess(e: Extern<MarkRT>, field: String): Extern<MarkRT> { Extern<MarkRT>(0) }
    public static func indexedAccess(e: Extern<MarkRT>, i: Any): Extern<MarkRT> { Extern<MarkRT>(0) }
    public static func memberUpdate(e: Extern<MarkRT>, f: String, v: Any): Unit { }
    public static func indexedUpdate(e: Extern<MarkRT>, i: Any, v: Any): Unit { }
    public static func functionCall(e: Extern<MarkRT>, args: Array<Any>): Extern<MarkRT> { Extern<MarkRT>(0) }
    public static func fromExtern<R>(h: Extern<MarkRT>): R { (Extern.getPayload(h) as R).getOrThrow() }
    public static func toExtern<R>(v: R): Extern<MarkRT> {
        gTrace += "conv;"
        Extern<MarkRT>(v)
    }
}

func firstOfPairs<T>(p: Array<(T, Extern<MarkRT>)>): T {
    p[0][0]
}

main(): Int64 {
    let r = firstOfPairs<String>([("a", 1)])
    println("unlocked:${r}")
    println(gTrace)
    0
}
