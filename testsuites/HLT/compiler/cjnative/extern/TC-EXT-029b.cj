/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt %f 2>&1 | compare %f
// ASSERT: scan-1 unsafe function or native function should be invoked in unsafe context

// TC-EXT-029b: conversions and dynamic operations that call an unsafe
// runtime function require an unsafe context
// Spec: TP 3.9 unsafe paragraph; s_matrix S-081.
// Intent: a runtime whose toExtern is unsafe -- the implicit conversion at a
//   non-unsafe call site reports the canonical diagnostic. Failure signal:
//   acceptance without the unsafe context.
class URT <: ForeignRuntime<URT> {
    public static func memberAccess(e: Extern<URT>, field: String): Extern<URT> { Extern<URT>(0) }
    public static func indexedAccess(e: Extern<URT>, i: Any): Extern<URT> { Extern<URT>(0) }
    public static func memberUpdate(e: Extern<URT>, f: String, v: Any): Unit { }
    public static func indexedUpdate(e: Extern<URT>, i: Any, v: Any): Unit { }
    public static func functionCall(e: Extern<URT>, args: Array<Any>): Extern<URT> { Extern<URT>(0) }
    public static func fromExtern<R>(h: Extern<URT>): R { (Extern.getPayload(h) as R).getOrThrow() }
    public unsafe static func toExtern<R>(v: R): Extern<URT> {
        Extern<URT>(v)
    }
}

func sink(p: Extern<URT>): Int64 {
    0
}

main(): Int64 {
    let r = sink(1)
    0
}
