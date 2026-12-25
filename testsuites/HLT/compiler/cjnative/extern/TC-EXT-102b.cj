/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt %f 2>&1 | compare %f
// ASSERT: scan expected 'integer type'
// ASSERT: scan invalid binary operator
// ASSERT: scan-4 error

// TC-EXT-102b: operators whose result is Extern-typed are rejected in
// Bool/integer positions -- the dynamic result is NOT Bool, ++/-- need an
// integer, && / || are not overloadable
// Spec: ARCH 3.2.1 examples 409-410 and 415-416; TP 3.5 rejected list
//   (if (e < 1), e && x, e++); TP 3.6 rejected list.
// Intent: if (e < 1), e && x, and e++ each fail with their canonical
//   diagnostics. Failure signal: any of the three accepted.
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
    let x = 1
    if (e < 1) {
        0
    }
    let _ = e && x
    e++
    0
}
