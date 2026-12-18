/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt %f 2>&1 | compare %f
// ASSERT: scan-3 a dynamic subscript of 'Extern' takes a single index

// TC-EXT-902: a dynamic subscript takes a single index -- in the read,
// update, and compound spellings alike
// Spec: TP 3.5 rejected list (e[0, 1]); ARCH 3.2.1 multi-index row;
//   s_matrix S-044.
// Intent: e[0, 1] (read), e[0, 1] = 1 (update), e[0, 1] += 1 (compound)
//   each report the canonical diagnostic. Failure signal: any accepted.
class QuietRT <: ForeignRuntime<QuietRT> {
    public static func memberAccess(e: Extern<QuietRT>, field: String): Extern<QuietRT> { Extern<QuietRT>(0) }
    public static func indexedAccess(e: Extern<QuietRT>, i: Any): Extern<QuietRT> { Extern<QuietRT>(0) }
    public static func memberUpdate(e: Extern<QuietRT>, f: String, v: Any): Unit { }
    public static func indexedUpdate(e: Extern<QuietRT>, i: Any, v: Any): Unit { }
    public static func functionCall(e: Extern<QuietRT>, args: Array<Any>): Extern<QuietRT> { Extern<QuietRT>(0) }
    public static func fromExtern<R>(h: Extern<QuietRT>): R { (Extern.getPayload(h) as R).getOrThrow() }
    public static func toExtern<R>(v: R): Extern<QuietRT> { Extern<QuietRT>(v) }
}

main(): Int64 {
    let e = QuietRT.toExtern<Int64>(0)
    let r1 = e[0, 1]
    e[0, 1] = 1
    e[0, 1] += 1
    0
}
