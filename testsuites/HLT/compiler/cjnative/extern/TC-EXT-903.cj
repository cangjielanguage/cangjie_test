/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt %f 2>&1 | compare %f
// ASSERT: scan-1 named argument cannot be used in variable function call
// ASSERT: scan-1 'inout' can only be used in a 'CFunc' calling
// ASSERT: scan-1 type incompatible in this compound assignment expression

// TC-EXT-903: dynamic calls reject named and inout arguments, and the
// logic compound assignments are Bool-only
// Spec: TP 3.5 rejected list (named/inout) + TP 3.6 rejected list (&&=);
//   s_matrix S-045/S-046/S-057.
// Intent: e.f(p: 1), e.f(inout x), and e.f &&= true each report their
//   canonical diagnostic. Failure signal: any accepted.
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
    var x = 1
    let r1 = e.f(p: 1)
    let r2 = e.f(inout x)
    e.f &&= true
    0
}
