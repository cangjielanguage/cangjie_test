/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt %f 2>&1 | compare %f
// ASSERT: scan ambiguous

// TC-EXT-007a: implicit conversions play no part in overload ranking -- an
// Int64 literal against Int64/Extern candidates is ambiguous
// Spec: ARCH 3.2.1 "Implicit conversions play no part in overload
//   resolution" example k(1); TP 3.4 bullet 1.
// Intent: With k(p: Int64) and k(p: Extern<RT>) both present, k(1) must fail
//   as ambiguous (no preference for the exact match or the conversion).
//   Failure signal: a silent candidate selection.
class QuietRT <: ForeignRuntime<QuietRT> {
    public static func memberAccess(e: Extern<QuietRT>, field: String): Extern<QuietRT> { throw ExternMemberAccessException("unused") }
    public static func indexedAccess(e: Extern<QuietRT>, i: Any): Extern<QuietRT> { throw ExternIndexedAccessException("unused") }
    public static func memberUpdate(e: Extern<QuietRT>, f: String, v: Any): Unit { throw ExternMemberAccessException("unused") }
    public static func indexedUpdate(e: Extern<QuietRT>, i: Any, v: Any): Unit { throw ExternIndexedAccessException("unused") }
    public static func functionCall(e: Extern<QuietRT>, args: Array<Any>): Extern<QuietRT> { throw ExternFunctionAccessException("unused") }
    public static func fromExtern<R>(h: Extern<QuietRT>): R { (Extern.getPayload(h) as R).getOrThrow() }
    public static func toExtern<R>(v: R): Extern<QuietRT> { Extern<QuietRT>(v) }
}

func k(p: Int64): Int64 {
    0
}

func k(p: Extern<QuietRT>): Int64 {
    0
}

main(): Int64 {
    let r = k(1)
    0
}
