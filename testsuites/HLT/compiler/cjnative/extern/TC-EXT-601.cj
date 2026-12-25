/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt %f 2>&1 | compare %f
// ASSERT: scan-1 mismatched types

// TC-EXT-601: an existing Array<Int64> is NOT converted where
// Array<Extern<RT>> is expected -- the solver accepts more than the check,
// and the check rejects both shapes
// Spec: ARCH 4.1.2 ("[1, 2] and an existing ints ... only the literal's
//   elements can be converted. The check of the argument rejects ints with
//   mismatched types"); TP 3.8; s_matrix S-071.
// Intent: two shapes (plain parameter and generic-pinned parameter) with an
//   existing array each fail with mismatched types. Failure signal: any
//   acceptance (the ARCH worked-example violation, seat 3 adjacent).
class QuietRT <: ForeignRuntime<QuietRT> {
    public static func memberAccess(e: Extern<QuietRT>, field: String): Extern<QuietRT> { Extern<QuietRT>(0) }
    public static func indexedAccess(e: Extern<QuietRT>, i: Any): Extern<QuietRT> { Extern<QuietRT>(0) }
    public static func memberUpdate(e: Extern<QuietRT>, f: String, v: Any): Unit { }
    public static func indexedUpdate(e: Extern<QuietRT>, i: Any, v: Any): Unit { }
    public static func functionCall(e: Extern<QuietRT>, args: Array<Any>): Extern<QuietRT> { Extern<QuietRT>(0) }
    public static func fromExtern<R>(h: Extern<QuietRT>): R { (Extern.getPayload(h) as R).getOrThrow() }
    public static func toExtern<R>(v: R): Extern<QuietRT> { Extern<QuietRT>(v) }
}

func arrParam(p: Array<Extern<QuietRT>>): Int64 {
    0
}

func genParam<T>(p: Array<Extern<QuietRT>>, x: T): T {
    x
}

main(): Int64 {
    let ints = [1, 2]
    let r1 = arrParam(ints)
    let r2 = genParam(ints, 0)
    0
}
