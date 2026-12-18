/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt %f 2>&1 | compare %f
// ASSERT: scan generics type arguments do not match the constraint of 'Struct-Extern

// TC-EXT-031: an enum does NOT satisfy T <: ForeignRuntime<T> -- static
// members of an enum do not count toward the interface conformance, so an
// enum runtime is rejected by the bound check (TP 3.2's declaration list
// names only classes, structs, and interfaces)
// Spec: ARCH 3.1 bound (T <: ForeignRuntime<T>); TP 3.2 declaration list
//   (no enum); s_matrix S-006 adjacent.
// Intent: an enum with all seven static functions declared still fails the
//   bound at every Extern<EnumRT> use. Failure signal: acceptance.
enum EnumRT {
    A
    public static func memberAccess(e: Extern<EnumRT>, field: String): Extern<EnumRT> { Extern<EnumRT>(0) }
    public static func indexedAccess(e: Extern<EnumRT>, i: Any): Extern<EnumRT> { Extern<EnumRT>(0) }
    public static func memberUpdate(e: Extern<EnumRT>, f: String, v: Any): Unit { }
    public static func indexedUpdate(e: Extern<EnumRT>, i: Any, v: Any): Unit { }
    public static func functionCall(e: Extern<EnumRT>, args: Array<Any>): Extern<EnumRT> { Extern<EnumRT>(0) }
    public static func fromExtern<R>(h: Extern<EnumRT>): R { (Extern.getPayload(h) as R).getOrThrow() }
    public static func toExtern<R>(v: R): Extern<EnumRT> { Extern<EnumRT>(v) }
}

main(): Int64 {
    let a: Extern<EnumRT> = EnumRT.toExtern<Int64>(1)
    let _ = a.f
    0
}
