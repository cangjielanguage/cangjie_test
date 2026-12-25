/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt %f 2>&1 | compare %f
// ASSERT: scan-1 cannot convert an integer literal to type 'Struct-String'

// TC-EXT-019: ordinary type errors next to a conversion are still reported
// -- converting one argument does not silence a sibling parameter error
// Spec: TP 3.3 rejected list ("ordinary type errors next to a conversion are
//   still reported, e.g. f(1, 2) with func f(p: Extern<RT>, s: String)");
//   s_matrix S-026.
// Intent: h(1, 2) with h(p: Extern<RT>, s: String) reports the String-side
//   mismatch while the Extern side converts. Failure signal: the sibling
//   error swallowed (exactly-one-diagnostic or acceptance).
class QuietRT <: ForeignRuntime<QuietRT> {
    public static func memberAccess(e: Extern<QuietRT>, field: String): Extern<QuietRT> { Extern<QuietRT>(0) }
    public static func indexedAccess(e: Extern<QuietRT>, i: Any): Extern<QuietRT> { Extern<QuietRT>(0) }
    public static func memberUpdate(e: Extern<QuietRT>, f: String, v: Any): Unit { }
    public static func indexedUpdate(e: Extern<QuietRT>, i: Any, v: Any): Unit { }
    public static func functionCall(e: Extern<QuietRT>, args: Array<Any>): Extern<QuietRT> { Extern<QuietRT>(0) }
    public static func fromExtern<R>(h: Extern<QuietRT>): R { (Extern.getPayload(h) as R).getOrThrow() }
    public static func toExtern<R>(v: R): Extern<QuietRT> { Extern<QuietRT>(v) }
}

func h(p: Extern<QuietRT>, s: String): Int64 {
    0
}

main(): Int64 {
    let r = h(1, 2)
    0
}
