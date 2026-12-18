/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt %f 2>&1 | compare %f
// ASSERT: scan-3 type arguments are not allowed on a dynamic member access of 'Extern'

// TC-EXT-901: a dynamic member access cannot carry type arguments -- in
// the read, call, and update spellings alike
// Spec: TP 3.5 rejected list (e.f<Int64>); ARCH 3.2.1 type-arguments row;
//   s_matrix S-043 (dev pins scan-8 across 8 forms).
// Intent: e.f<Int64> (read), e.f<Int64>(1) (call), e.f<Int64> = 1 (update)
//   each report the canonical diagnostic. Failure signal: any spelling
//   accepted or a missing report.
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
    let r1 = e.f<Int64>
    e.f<Int64>(1)
    e.f<Int64> = 1
    0
}
