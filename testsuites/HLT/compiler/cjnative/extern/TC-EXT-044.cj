/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt %f 2>&1 | compare %f
// ASSERT: scan-4 expected 'integer type'

// TC-EXT-044: increment and decrement on Extern values are rejected in every
// spelling -- the operand must be an integer type
// Spec: TP 3.5/3.6 rejected lists (e++, e.f--, e[0]++); s_matrix S-058.
// Intent: e.f++, e.f--, e[0]++ and e[0]-- each report the canonical
//   "expected 'integer type'" diagnostic (four total). Failure signal: any
//   spelling accepted or a missing report.
class Q2RT <: ForeignRuntime<Q2RT> {
    public static func memberAccess(e: Extern<Q2RT>, field: String): Extern<Q2RT> { Extern<Q2RT>(0) }
    public static func indexedAccess(e: Extern<Q2RT>, i: Any): Extern<Q2RT> { Extern<Q2RT>(0) }
    public static func memberUpdate(e: Extern<Q2RT>, f: String, v: Any): Unit { }
    public static func indexedUpdate(e: Extern<Q2RT>, i: Any, v: Any): Unit { }
    public static func functionCall(e: Extern<Q2RT>, args: Array<Any>): Extern<Q2RT> { Extern<Q2RT>(0) }
    public static func fromExtern<R>(h: Extern<Q2RT>): R { (Extern.getPayload(h) as R).getOrThrow() }
    public static func toExtern<R>(v: R): Extern<Q2RT> { Extern<Q2RT>(v) }
}

main(): Int64 {
    let e = Q2RT.toExtern<Int64>(0)
    e.f++
    e.f--
    e[0]++
    e[0]--
    0
}
