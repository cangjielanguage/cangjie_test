/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt %f 2>&1 | compare %f
// ASSERT: scan-3 extending type 'Struct-Extern

// TC-EXT-804a: extending Extern<T> is forbidden in all three spellings
// (direct, generic with the constraint, and through a type alias)
// Spec: ARCH 4.1.1 / TP 3.9 extend paragraph; s_matrix S-074.
// Intent: extend Extern<RT>, extend<T> Extern<T> where ..., and
//   extend<T> ForeignValue<T> via the alias each report "extending type
//   'Struct-Extern...' is not allowed". Failure signal: any spelling
//   accepted.
class QuietRT <: ForeignRuntime<QuietRT> {
    public static func memberAccess(e: Extern<QuietRT>, field: String): Extern<QuietRT> { Extern<QuietRT>(0) }
    public static func indexedAccess(e: Extern<QuietRT>, i: Any): Extern<QuietRT> { Extern<QuietRT>(0) }
    public static func memberUpdate(e: Extern<QuietRT>, f: String, v: Any): Unit { }
    public static func indexedUpdate(e: Extern<QuietRT>, i: Any, v: Any): Unit { }
    public static func functionCall(e: Extern<QuietRT>, args: Array<Any>): Extern<QuietRT> { Extern<QuietRT>(0) }
    public static func fromExtern<R>(h: Extern<QuietRT>): R { (Extern.getPayload(h) as R).getOrThrow() }
    public static func toExtern<R>(v: R): Extern<QuietRT> { Extern<QuietRT>(v) }
}

type ForeignValue<T> = Extern<T>

extend Extern<QuietRT> {
}

extend<QuietRT> Extern<QuietRT> {
}

extend<T> ForeignValue<T> where T <: ForeignRuntime<T> {
}

main(): Int64 {
    0
}
