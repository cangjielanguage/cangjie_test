/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt %f 2>&1 | compare %f
// ASSERT: scan-4 can not instantiate

// TC-EXT-904: Extern<Nothing> may exist in type positions but constructing
// it, implicitly converting to it, calling getPayload, or using it as a
// dynamic receiver all report the instantiation diagnostic
// Spec: TP 3.2 Extern<Nothing> paragraph; ARCH 4.4 ChkExternRuntime;
//   s_matrix S-015/K-005.
// Intent: four forms each report "can not instantiate 'Generics-T' by
//   'Nothing'...". Failure signal: any form accepted or a missing report.
class QuietRT <: ForeignRuntime<QuietRT> {
    public static func memberAccess(e: Extern<QuietRT>, field: String): Extern<QuietRT> { Extern<QuietRT>(0) }
    public static func indexedAccess(e: Extern<QuietRT>, i: Any): Extern<QuietRT> { Extern<QuietRT>(0) }
    public static func memberUpdate(e: Extern<QuietRT>, f: String, v: Any): Unit { }
    public static func indexedUpdate(e: Extern<QuietRT>, i: Any, v: Any): Unit { }
    public static func functionCall(e: Extern<QuietRT>, args: Array<Any>): Extern<QuietRT> { Extern<QuietRT>(0) }
    public static func fromExtern<R>(h: Extern<QuietRT>): R { (Extern.getPayload(h) as R).getOrThrow() }
    public static func toExtern<R>(v: R): Extern<QuietRT> { Extern<QuietRT>(v) }
}

func nothingParam(e: Extern<Nothing>): Int64 {
    let _ = e.g
    0
}

main(): Int64 {
    let c1 = Extern<Nothing>(1)
    let c2: Extern<Nothing> = QuietRT.toExtern<Int64>(0)
    let c3 = Extern<Nothing>.getPayload(c1)
    let r = nothingParam(c1)
    0
}
