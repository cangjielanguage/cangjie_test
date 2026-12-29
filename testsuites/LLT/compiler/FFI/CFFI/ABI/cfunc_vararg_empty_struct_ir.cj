// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// (Linux and x86) EXEC-PIPE-0: %frontendCompiler %dump-ir --dump-to-screen %f -o %n.%middle 2>&1 | compare %f
// (Linux and x86) ASSERT: regex-begin define .*@.*callOneEmpty.*
// (Linux and x86) ASSERT: regex-after fpext float %[0-9a-zA-Z_.]+ to double
// (Linux and x86) ASSERT: regex-after call i64 \(i32, \.\.\.\) @c_vararg_empty_f32\(i32 noundef 10, double %[0-9a-zA-Z_.]+\)
// (Linux and x86) ASSERT: regex-begin define .*@.*callTwoEmptyInts.*
// (Linux and x86) ASSERT: regex-after sext i8 %[0-9a-zA-Z_.]+ to i32
// (Linux and x86) ASSERT: regex-after zext i8 %[0-9a-zA-Z_.]+ to i32
// (Linux and x86) ASSERT: regex-after sext i16 %[0-9a-zA-Z_.]+ to i32
// (Linux and x86) ASSERT: regex-after zext i16 %[0-9a-zA-Z_.]+ to i32
// (Linux and x86) ASSERT: regex-after call i64 \(i8, float, i32, \.\.\.\) @c_vararg_two_empty_ints\(i8 noundef signext -3, float 1\.500000e\+00, i32 noundef 7, i32 %[0-9a-zA-Z_.]+, i32 %[0-9a-zA-Z_.]+, i32 %[0-9a-zA-Z_.]+, i32 %[0-9a-zA-Z_.]+\)
// (Linux and x86) ASSERT: regex-begin define .*@.*callTwoEmptyMisc.*
// (Linux and x86) ASSERT: regex-after zext i1 %[0-9a-zA-Z_.]+ to i32
// (Linux and x86) ASSERT: regex-after fpext float %[0-9a-zA-Z_.]+ to double
// (Linux and x86) ASSERT: regex-after call i64 \(i8, float, i32, \.\.\.\) @c_vararg_two_empty_misc\(i8 noundef signext -3, float 1\.500000e\+00, i32 noundef 7, i32 %[0-9a-zA-Z_.]+, double %[0-9a-zA-Z_.]+\)
// (Linux and x86) ASSERT: regex-begin define .*@.*callAllEmpty.*
// (Linux and x86) ASSERT: regex-after fpext float %[0-9a-zA-Z_.]+ to double
// (Linux and x86) ASSERT: regex-after call i64 \(\.\.\.\) @c_vararg_all_empty\(double %[0-9a-zA-Z_.]+\)
// (Linux and x86) ASSERT: regex-begin define .*@.*callSretExpand.*
// (Linux and x86) ASSERT: regex-after sext i8 %[0-9a-zA-Z_.]+ to i32
// (Linux and x86) ASSERT: regex-after fpext float %[0-9a-zA-Z_.]+ to double
// (Linux and x86) ASSERT: regex-after call void \(%"record\.default:S24"\*, i64, i64, \.\.\.\) @c_vararg_sret_expand\(%"record\.default:S24"\* noalias sret\(%"record\.default:S24"\) %[0-9a-zA-Z_.]+, i64 noundef %[0-9a-zA-Z_.]+, i64 noundef %[0-9a-zA-Z_.]+, i32 %[0-9a-zA-Z_.]+, double %[0-9a-zA-Z_.]+\)

@C
struct Empty {}

@C
struct OnlyZeroVA {
    public var z: VArray<Int64, $0> = []
}

@C
struct Big {
    public var a: Int64 = 0
    public var b: Int64 = 0
}

@C
struct S24 {
    public var x: Int64 = 0
    public var y: Int64 = 0
    public var z: Int64 = 0
}

foreign func c_vararg_empty_f32(e: Empty, tag: Int32, ...): Int64

foreign func c_vararg_two_empty_ints(e: Empty, z: OnlyZeroVA, iFixed: Int8, fFixed: Float32, tag: Int32, ...): Int64

foreign func c_vararg_two_empty_misc(e: Empty, z: OnlyZeroVA, iFixed: Int8, fFixed: Float32, tag: Int32, ...): Int64

foreign func c_vararg_all_empty(e: Empty, ...): Int64

foreign func c_vararg_sret_expand(e: Empty, b: Big, ...): S24

unsafe func callOneEmpty(fVal: Float32): Int64 {
    c_vararg_empty_f32(Empty(), 10, fVal)
}

unsafe func callTwoEmptyInts(vI8: Int8, vU8: UInt8, vI16: Int16, vU16: UInt16): Int64 {
    c_vararg_two_empty_ints(Empty(), OnlyZeroVA(), Int8(-3), Float32(1.5), 7, vI8, vU8, vI16, vU16)
}

unsafe func callTwoEmptyMisc(vBool: Bool, vF32: Float32): Int64 {
    c_vararg_two_empty_misc(Empty(), OnlyZeroVA(), Int8(-3), Float32(1.5), 7, vBool, vF32)
}

unsafe func callAllEmpty(vF32: Float32): Int64 {
    c_vararg_all_empty(Empty(), vF32)
}

unsafe func callSretExpand(vI8: Int8, vF32: Float32): S24 {
    c_vararg_sret_expand(Empty(), Big(), Empty(), vI8, vF32)
}

unsafe main() {
    println(callOneEmpty(Float32(3.25)))
    println(callTwoEmptyInts(Int8(-5), UInt8(200), Int16(-300), UInt16(60000)))
    println(callTwoEmptyMisc(true, Float32(2.5)))
    println(callAllEmpty(Float32(2.5)))
    println(callSretExpand(Int8(-5), Float32(2.5)).x)
}
