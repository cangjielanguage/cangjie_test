// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %f -o %output %cmp_utest_opt
// RUN-EXEC: %run %run_opt %output %run_utest_opt %run_args

// EXEC: %compiler %cmp_opt -O1 %f -o %output %cmp_utest_opt
// RUN-EXEC: %run %run_opt %output %run_utest_opt %run_args

// EXEC: %compiler %cmp_opt -O2 %f -o %output %cmp_utest_opt
// RUN-EXEC: %run %run_opt %output %run_utest_opt %run_args

// EXEC: %compiler %cmp_opt -Os %f -o %output %cmp_utest_opt
// RUN-EXEC: %run %run_opt %output %run_utest_opt %run_args

// EXEC: %compiler %cmp_opt -Oz %f -o %output %cmp_utest_opt
// RUN-EXEC: %run %run_opt %output %run_utest_opt %run_args

import std.unittest.*
import std.unittest.testmacro.*

const WIDTH_MSG = "Overshift: Value of right operand is greater than or equal to the width of left operand!"
const NEG_MSG = "Overshift: Negative shift count!"

func shiftExceptionMessage<T>(action: () -> T): String {
    try {
        let _ = action()
        return "unexpected return without exception"
    } catch (e: ArithmeticException) {
        return e.message
    }
}

@Attribute[NoInline]
func shlI8(x: Int64, n: Int8): Int64 { x << n }
@Attribute[NoInline]
func shrI8(x: Int64, n: Int8): Int64 { x >> n }
@Attribute[NoInline]
func shlI16(x: Int64, n: Int16): Int64 { x << n }
@Attribute[NoInline]
func shrI16(x: Int64, n: Int16): Int64 { x >> n }
@Attribute[NoInline]
func shlI32(x: Int64, n: Int32): Int64 { x << n }
@Attribute[NoInline]
func shrI32(x: Int64, n: Int32): Int64 { x >> n }
@Attribute[NoInline]
func shlI64(x: Int64, n: Int64): Int64 { x << n }
@Attribute[NoInline]
func shrI64(x: Int64, n: Int64): Int64 { x >> n }

@Attribute[NoInline]
func shlU8(x: Int64, n: UInt8): Int64 { x << n }
@Attribute[NoInline]
func shrU8(x: Int64, n: UInt8): Int64 { x >> n }
@Attribute[NoInline]
func shlU16(x: Int64, n: UInt16): Int64 { x << n }
@Attribute[NoInline]
func shrU16(x: Int64, n: UInt16): Int64 { x >> n }
@Attribute[NoInline]
func shlU32(x: Int64, n: UInt32): Int64 { x << n }
@Attribute[NoInline]
func shrU32(x: Int64, n: UInt32): Int64 { x >> n }
@Attribute[NoInline]
func shlU64(x: Int64, n: UInt64): Int64 { x << n }
@Attribute[NoInline]
func shrU64(x: Int64, n: UInt64): Int64 { x >> n }

@Attribute[NoInline]
func shlInt8(x: Int8, n: Int8): Int8 { x << n }
@Attribute[NoInline]
func shlInt8UInt8(x: Int8, n: UInt8): Int8 { x << n }
@Attribute[NoInline]
func shlUInt8(x: UInt8, n: UInt8): UInt8 { x << n }
@Attribute[NoInline]
func shrUInt8(x: UInt8, n: UInt8): UInt8 { x >> n }
@Attribute[NoInline]
func shlUInt16(x: UInt16, n: UInt16): UInt16 { x << n }
@Attribute[NoInline]
func shrUInt16(x: UInt16, n: UInt16): UInt16 { x >> n }
@Attribute[NoInline]
func shlUInt32(x: UInt32, n: UInt32): UInt32 { x << n }
@Attribute[NoInline]
func shrUInt32(x: UInt32, n: UInt32): UInt32 { x >> n }
@Attribute[NoInline]
func shlUInt64(x: UInt64, n: UInt64): UInt64 { x << n }
@Attribute[NoInline]
func shrUInt64(x: UInt64, n: UInt64): UInt64 { x >> n }

@Test
class OvershiftBoundariesTest {
    @TestCase
    func testInt8RightOperand(): Unit {
        @Expect(shlI8(1, 0i8), 1)
        @Expect(shrI8(1, 0i8), 1)
        @Expect(shlI8(1, 63i8), Int64.Min)
        @Expect(shrI8(1, 63i8), 0)
        @Expect(shiftExceptionMessage({ => shlI8(1, 64i8) }), WIDTH_MSG)
        @Expect(shiftExceptionMessage({ => shrI8(1, 64i8) }), WIDTH_MSG)
        @Expect(shiftExceptionMessage({ => shlI8(1, -1i8) }), NEG_MSG)
        @Expect(shiftExceptionMessage({ => shrI8(1, -1i8) }), NEG_MSG)
    }

    @TestCase
    func testInt16RightOperand(): Unit {
        @Expect(shlI16(1, 0i16), 1)
        @Expect(shrI16(1, 0i16), 1)
        @Expect(shlI16(1, 63i16), Int64.Min)
        @Expect(shrI16(1, 63i16), 0)
        @Expect(shiftExceptionMessage({ => shlI16(1, 64i16) }), WIDTH_MSG)
        @Expect(shiftExceptionMessage({ => shrI16(1, 64i16) }), WIDTH_MSG)
        @Expect(shiftExceptionMessage({ => shlI16(1, -1i16) }), NEG_MSG)
        @Expect(shiftExceptionMessage({ => shrI16(1, -1i16) }), NEG_MSG)
    }

    @TestCase
    func testInt32RightOperand(): Unit {
        @Expect(shlI32(1, 0i32), 1)
        @Expect(shrI32(1, 0i32), 1)
        @Expect(shlI32(1, 63i32), Int64.Min)
        @Expect(shrI32(1, 63i32), 0)
        @Expect(shiftExceptionMessage({ => shlI32(1, 64i32) }), WIDTH_MSG)
        @Expect(shiftExceptionMessage({ => shrI32(1, 64i32) }), WIDTH_MSG)
        @Expect(shiftExceptionMessage({ => shlI32(1, -1i32) }), NEG_MSG)
        @Expect(shiftExceptionMessage({ => shrI32(1, -1i32) }), NEG_MSG)
    }

    @TestCase
    func testInt64RightOperand(): Unit {
        @Expect(shlI64(1, 0i64), 1)
        @Expect(shrI64(1, 0i64), 1)
        @Expect(shlI64(1, 63i64), Int64.Min)
        @Expect(shrI64(1, 63i64), 0)
        @Expect(shiftExceptionMessage({ => shlI64(1, 64i64) }), WIDTH_MSG)
        @Expect(shiftExceptionMessage({ => shrI64(1, 64i64) }), WIDTH_MSG)
        @Expect(shiftExceptionMessage({ => shlI64(1, -1i64) }), NEG_MSG)
        @Expect(shiftExceptionMessage({ => shrI64(1, -1i64) }), NEG_MSG)
    }

    @TestCase
    func testUInt8RightOperand(): Unit {
        @Expect(shlU8(1, 0u8), 1)
        @Expect(shrU8(1, 0u8), 1)
        @Expect(shlU8(1, 63u8), Int64.Min)
        @Expect(shrU8(1, 63u8), 0)
        @Expect(shiftExceptionMessage({ => shlU8(1, 64u8) }), WIDTH_MSG)
        @Expect(shiftExceptionMessage({ => shrU8(1, 64u8) }), WIDTH_MSG)
        @Expect(shiftExceptionMessage({ => shlU8(1, 128u8) }), WIDTH_MSG)
        @Expect(shiftExceptionMessage({ => shrU8(1, 128u8) }), WIDTH_MSG)
        @Expect(shiftExceptionMessage({ => shlU8(1, 200u8) }), WIDTH_MSG)
        @Expect(shiftExceptionMessage({ => shrU8(1, 200u8) }), WIDTH_MSG)
    }

    @TestCase
    func testUInt16RightOperand(): Unit {
        @Expect(shlU16(1, 0u16), 1)
        @Expect(shrU16(1, 0u16), 1)
        @Expect(shlU16(1, 63u16), Int64.Min)
        @Expect(shrU16(1, 63u16), 0)
        @Expect(shiftExceptionMessage({ => shlU16(1, 64u16) }), WIDTH_MSG)
        @Expect(shiftExceptionMessage({ => shrU16(1, 64u16) }), WIDTH_MSG)
        @Expect(shiftExceptionMessage({ => shlU16(1, 0x8000u16) }), WIDTH_MSG)
        @Expect(shiftExceptionMessage({ => shrU16(1, 0x8000u16) }), WIDTH_MSG)
    }

    @TestCase
    func testUInt32RightOperand(): Unit {
        @Expect(shlU32(1, 0u32), 1)
        @Expect(shrU32(1, 0u32), 1)
        @Expect(shlU32(1, 63u32), Int64.Min)
        @Expect(shrU32(1, 63u32), 0)
        @Expect(shiftExceptionMessage({ => shlU32(1, 64u32) }), WIDTH_MSG)
        @Expect(shiftExceptionMessage({ => shrU32(1, 64u32) }), WIDTH_MSG)
        @Expect(shiftExceptionMessage({ => shlU32(1, 0x80000000u32) }), WIDTH_MSG)
        @Expect(shiftExceptionMessage({ => shrU32(1, 0x80000000u32) }), WIDTH_MSG)
    }

    @TestCase
    func testUInt64RightOperand(): Unit {
        @Expect(shlU64(1, 0u64), 1)
        @Expect(shrU64(1, 0u64), 1)
        @Expect(shlU64(1, 63u64), Int64.Min)
        @Expect(shrU64(1, 63u64), 0)
        @Expect(shiftExceptionMessage({ => shlU64(1, 64u64) }), WIDTH_MSG)
        @Expect(shiftExceptionMessage({ => shrU64(1, 64u64) }), WIDTH_MSG)
        @Expect(shiftExceptionMessage({ => shlU64(1, 0x8000000000000000u64) }), WIDTH_MSG)
        @Expect(shiftExceptionMessage({ => shrU64(1, 0x8000000000000000u64) }), WIDTH_MSG)
    }

    @TestCase
    func testLeftOperandWidthBoundaries(): Unit {
        @Expect(shlInt8(1i8, 7i8), -128i8)
        @Expect(shlInt8UInt8(1i8, 7u8), -128i8)
        @Expect(shiftExceptionMessage({ => shlInt8(1i8, 8i8) }), WIDTH_MSG)
        @Expect(shiftExceptionMessage({ => shlInt8(1i8, -1i8) }), NEG_MSG)
        @Expect(shiftExceptionMessage({ => shlInt8UInt8(1i8, 200u8) }), WIDTH_MSG)

        @Expect(shlUInt8(1u8, 7u8), 128u8)
        @Expect(shrUInt8(128u8, 7u8), 1u8)
        @Expect(shiftExceptionMessage({ => shlUInt8(1u8, 8u8) }), WIDTH_MSG)
        @Expect(shiftExceptionMessage({ => shrUInt8(1u8, 8u8) }), WIDTH_MSG)
        @Expect(shiftExceptionMessage({ => shlUInt8(1u8, 128u8) }), WIDTH_MSG)
        @Expect(shiftExceptionMessage({ => shrUInt8(1u8, 128u8) }), WIDTH_MSG)

        @Expect(shlUInt16(1u16, 15u16), 32768u16)
        @Expect(shrUInt16(32768u16, 15u16), 1u16)
        @Expect(shiftExceptionMessage({ => shlUInt16(1u16, 16u16) }), WIDTH_MSG)
        @Expect(shiftExceptionMessage({ => shrUInt16(1u16, 16u16) }), WIDTH_MSG)
        @Expect(shiftExceptionMessage({ => shlUInt16(1u16, 0x8000u16) }), WIDTH_MSG)
        @Expect(shiftExceptionMessage({ => shrUInt16(1u16, 0x8000u16) }), WIDTH_MSG)

        @Expect(shlUInt32(1u32, 31u32), 2147483648u32)
        @Expect(shrUInt32(2147483648u32, 31u32), 1u32)
        @Expect(shiftExceptionMessage({ => shlUInt32(1u32, 32u32) }), WIDTH_MSG)
        @Expect(shiftExceptionMessage({ => shrUInt32(1u32, 32u32) }), WIDTH_MSG)
        @Expect(shiftExceptionMessage({ => shlUInt32(1u32, 0x80000000u32) }), WIDTH_MSG)
        @Expect(shiftExceptionMessage({ => shrUInt32(1u32, 0x80000000u32) }), WIDTH_MSG)

        @Expect(shlUInt64(1u64, 63u64), 9223372036854775808u64)
        @Expect(shrUInt64(9223372036854775808u64, 63u64), 1u64)
        @Expect(shiftExceptionMessage({ => shlUInt64(1u64, 64u64) }), WIDTH_MSG)
        @Expect(shiftExceptionMessage({ => shrUInt64(1u64, 64u64) }), WIDTH_MSG)
        @Expect(shiftExceptionMessage({ => shlUInt64(1u64, 0x8000000000000000u64) }), WIDTH_MSG)
        @Expect(shiftExceptionMessage({ => shrUInt64(1u64, 0x8000000000000000u64) }), WIDTH_MSG)
        @Expect(shiftExceptionMessage({ => shlUInt64(1u64, UInt64.Max) }), WIDTH_MSG)
        @Expect(shiftExceptionMessage({ => shrUInt64(1u64, UInt64.Max) }), WIDTH_MSG)
    }
}
