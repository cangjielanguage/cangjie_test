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
// ASSERT: scan rt-int:1
// ASSERT: scan rt-str:ok
// ASSERT: scan rt-arr:2
// ASSERT: scan rt-tpl:7
// ASSERT: scan rt-opt:9

// TC-EXT-401: Extern<RT>(v) followed by getPayload returns v unchanged for
// every carrier kind (scalar, String, Array, tuple, Option)
// Spec: TP 3.1 (Extern<RT>(v) wraps any value; getPayload returns the
//   original); s_matrix S-002.
// Intent: five round trips print their recovered values; any payload
//   mangling turns the value anchors red.
class PayRT <: ForeignRuntime<PayRT> {
    public static func memberAccess(e: Extern<PayRT>, field: String): Extern<PayRT> { Extern<PayRT>(0) }
    public static func indexedAccess(e: Extern<PayRT>, i: Any): Extern<PayRT> { Extern<PayRT>(0) }
    public static func memberUpdate(e: Extern<PayRT>, f: String, v: Any): Unit { }
    public static func indexedUpdate(e: Extern<PayRT>, i: Any, v: Any): Unit { }
    public static func functionCall(e: Extern<PayRT>, args: Array<Any>): Extern<PayRT> { Extern<PayRT>(0) }
    public static func fromExtern<R>(h: Extern<PayRT>): R { (Extern.getPayload(h) as R).getOrThrow() }
    public static func toExtern<R>(v: R): Extern<PayRT> { Extern<PayRT>(v) }
}

main(): Int64 {
    let i = PayRT.toExtern<Int64>(1)
    println("rt-int:${(Extern.getPayload(i) as Int64).getOrThrow()}")
    let s = PayRT.toExtern<String>("ok")
    println("rt-str:${(Extern.getPayload(s) as String).getOrThrow()}")
    let a = PayRT.toExtern<Array<Int64>>([1, 2])
    let arr = (Extern.getPayload(a) as Array<Int64>).getOrThrow()
    println("rt-arr:${arr.size}")
    let t = PayRT.toExtern<(Int64, Bool)>((7, true))
    let tp = (Extern.getPayload(t) as (Int64, Bool)).getOrThrow()
    println("rt-tpl:${tp[0]}")
    let o = PayRT.toExtern<Option<Int64>>(Some(9))
    let oo = (Extern.getPayload(o) as Option<Int64>).getOrThrow()
    println("rt-opt:${oo.getOrThrow()}")
    0
}
