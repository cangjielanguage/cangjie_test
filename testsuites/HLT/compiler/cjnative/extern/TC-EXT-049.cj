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
// ASSERT: scan boxed:a

// TC-EXT-049: inference coexists with conversions at checked tuple literal
// elements even when the tuple literal is then boxed in Option
// Spec: TP 3.8 ("Inference can coexist with conversions at checked tuple
//   literal elements and lambda results, including a tuple literal that is
//   then boxed in Option"); s_matrix S-067.
// Intent: g(Some(("a", 1))) against an Option<(T, Extern<RT>)> parameter
//   infers T=String inside the boxed tuple and converts the literal 1
//   exactly once (conv marker once, result "a"). Failure signal: an
//   inference failure or a missing conversion. Currently stays RED: the
//   compiler cannot check the literal inside Some(...) (the conversion is
//   not consulted there); it turns green once the check applies the
//   conversion inside the boxed tuple.
var gTrace: String = ""

class BxRT <: ForeignRuntime<BxRT> {
    public static func memberAccess(e: Extern<BxRT>, field: String): Extern<BxRT> { Extern<BxRT>(0) }
    public static func indexedAccess(e: Extern<BxRT>, i: Any): Extern<BxRT> { Extern<BxRT>(0) }
    public static func memberUpdate(e: Extern<BxRT>, f: String, v: Any): Unit { }
    public static func indexedUpdate(e: Extern<BxRT>, i: Any, v: Any): Unit { }
    public static func functionCall(e: Extern<BxRT>, args: Array<Any>): Extern<BxRT> { Extern<BxRT>(0) }
    public static func fromExtern<R>(h: Extern<BxRT>): R { (Extern.getPayload(h) as R).getOrThrow() }
    public static func toExtern<R>(v: R): Extern<BxRT> {
        gTrace += "conv;"
        Extern<BxRT>(v)
    }
}

func g<T>(p: Option<(T, Extern<BxRT>)>): T {
    p.getOrThrow()[0]
}

main(): Int64 {
    let r = g(Some(("a", 1)))
    println("boxed:${r}")
    println(gTrace)
    0
}
