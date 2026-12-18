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
// ASSERT: scan arr-lit:size=2
// ASSERT: scan arr-conv:2

// TC-EXT-048: when the parameter type is already concrete
// (Array<Extern<RT>>), the literal's ELEMENTS convert and T is inferred from
// another argument
// Spec: TP 3.8 ("When the parameter type is already concrete, as in
//   func f<T>(x: T, p: Array<Extern<RT>>), f(0, [1, 2]) can infer T and
//   convert the literal elements"); s_matrix S-069.
// Intent: f(0, [1, 2]) infers T=Int64 and converts BOTH literal elements
//   (two conv markers in the trace, size=2, conv count=2). Failure signal: a
//   missing conversion or an inference failure.
var gTrace: String = ""
var gConvs: Int64 = 0

class ALRT <: ForeignRuntime<ALRT> {
    public static func memberAccess(e: Extern<ALRT>, field: String): Extern<ALRT> { Extern<ALRT>(0) }
    public static func indexedAccess(e: Extern<ALRT>, i: Any): Extern<ALRT> { Extern<ALRT>(0) }
    public static func memberUpdate(e: Extern<ALRT>, f: String, v: Any): Unit { }
    public static func indexedUpdate(e: Extern<ALRT>, i: Any, v: Any): Unit { }
    public static func functionCall(e: Extern<ALRT>, args: Array<Any>): Extern<ALRT> { Extern<ALRT>(0) }
    public static func fromExtern<R>(h: Extern<ALRT>): R { (Extern.getPayload(h) as R).getOrThrow() }
    public static func toExtern<R>(v: R): Extern<ALRT> {
        gConvs += 1
        gTrace += "conv;"
        Extern<ALRT>(v)
    }
}

func f<T>(x: T, p: Array<Extern<ALRT>>): Int64 {
    p.size
}

main(): Int64 {
    let n = f(0, [1, 2])
    println("arr-lit:size=${n}")
    println("arr-conv:${gConvs}")
    println(gTrace)
    0
}
