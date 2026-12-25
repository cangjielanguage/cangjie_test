/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt %f 2>&1 | compare %f
// ASSERT: scan-1 should implement interface 'ToString'
// ASSERT: scan-1 mismatched types
// ASSERT: scan-1 exceeds the value range of type 'Int64'

// TC-EXT-025a: direct interpolation of an Extern value is rejected (no
// ToString), a while condition of type Extern is rejected, and an
// unsuffixed integer index beyond the default Int64 range is rejected
// Spec: TP 3.5 rejected list (direct interpolation "${e.f}", while (e),
//   "an unsuffixed integer literal index out of the default Int64 range");
//   s_matrix S-048-adjacent/S-049/S-050.
// Intent: three canonical rejections. Failure signal: any accepted.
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
    let s = "${e.f}"
    while (e) {
        0
    }
    let _ = e[0x8000000000000000]
    0
}
