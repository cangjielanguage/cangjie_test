/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 * 
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 1
// EXEC: %compiler %cmp_opt %f -o %output %cmp_utest_opt
// RUN-EXEC: %run %run_opt %output %run_utest_opt %run_args 

import std.unittest.*
import std.unittest.testmacro.*

func op64(v: Int64): Int64 { return v }
func op8(v: Int8): Int8 { return v }
func op16(v: Int16): Int16 { return v }
func op32(v: Int32): Int32 { return v }
func opu8(v: UInt8): UInt8 { return v }
func opu32(v: UInt32): UInt32 { return v }
func opf(v: Float64): Float64 { return v }

func ov64(a: Int64, b: Int64, op: (Int64, Int64) -> Int64): String {
    probeOv({ => let _ = op(a, b) })
}

func ov8(a: Int8, b: Int8, op: (Int8, Int8) -> Int8): String {
    probeOv({ => let _ = op(a, b) })
}

func ov16(a: Int16, b: Int16, op: (Int16, Int16) -> Int16): String {
    probeOv({ => let _ = op(a, b) })
}

func ov32(a: Int32, b: Int32, op: (Int32, Int32) -> Int32): String {
    probeOv({ => let _ = op(a, b) })
}

func ovu8(a: UInt8, b: UInt8, op: (UInt8, UInt8) -> UInt8): String {
    probeOv({ => let _ = op(a, b) })
}

func ovu32(a: UInt32, b: UInt32, op: (UInt32, UInt32) -> UInt32): String {
    probeOv({ => let _ = op(a, b) })
}

func probeOv(body: () -> Unit): String {
    try {
        body()
        return "NO-THROW"
    } catch (e: OverflowException) {
        return "OV:${e.message}"
    } catch (e: ArithmeticException) {
        return "AE:${e.message}"
    } catch (e: Exception) {
        return "EX:${e.message}"
    }
}

func incOverflow(): Unit {
    var inc = op64(9223372036854775807)
    inc += 1
}

func toI8(v: Int64): Int8 { return Int8(v) }
func toU8(v: Int64): UInt8 { return UInt8(v) }
func toI32(v: Int64): Int32 { return Int32(v) }
func toU64(v: Int64): UInt64 { return UInt64(v) }
func toI8f(v: Float64): Int8 { return Int8(v) }

@Test
class TestNumSemantics {
    @TestCase
    func runtimeOverflowThrowsCatchable(): Unit {
        let imax = op64(9223372036854775807)
        let imin = op64(-9223372036854775808)
        let one = op64(1)
        @Expect(ov64(imax, one, { x, y => x + y }).startsWith("OV:"), true)
        @Expect(ov64(imin, one, { x, y => x - y }).startsWith("OV:"), true)
        @Expect(ov64(imax, op64(2), { x, y => x * y }).startsWith("OV:"), true)
        @Expect(ov64(imin, -1, { x, y => x * y }).startsWith("OV:"), true)
        @AssertThrows[OverflowException](incOverflow())
        @Expect(ov8(op8(127), op8(1), { x, y => x + y }).startsWith("OV:"), true)
        @Expect(ovu8(opu8(0), opu8(1), { x, y => x - y }).startsWith("OV:"), true)
        @Expect(ovu32(opu32(4294967295), opu32(1), { x, y => x + y }).startsWith("OV:"), true)
        @Expect(ov16(op16(-32768), op16(-1), { x, y => x * y }).startsWith("OV:"), true)
        @Expect(ov32(op32(-2147483648), op32(-1), { x, y => x * y }).startsWith("OV:"), true)
    }

    @TestCase
    func runtimeSumMaxMin(): Unit {
        let imax = op64(9223372036854775807)
        let imin = op64(-9223372036854775808)
        @Expect(imax + imin, -1)
    }

    @TestCase
    func shiftBeyondWidthThrows(): Unit {
        let one = op64(1)
        let s64 = op64(64)
        let sneg = op64(-1)
        @Expect(ov64(one, s64, { x, y => x << y }).startsWith("AE:") && ov64(one, s64, { x, y => x << y }).contains("Overshift"), true)
        @Expect(ov64(one, sneg, { x, y => x << y }).contains("Negative shift"), true)
        @Expect(ov64(-1, s64, { x, y => x >> y }).startsWith("AE:"), true)
        let u1 = opu8(1)
        @Expect(ovu8(u1, opu8(8), { x, y => x << y }).startsWith("AE:"), true)
    }

    @TestCase
    func shiftInWidthOk(): Unit {
        let one = op64(1)
        let s63 = op64(63)
        @Expect(one << s63, -9223372036854775808)
        @Expect(1 << 3, 8)
        @Expect(-8 >> 1, -4)
    }

    @TestCase
    func divModZeroThrows(): Unit {
        let one = op64(1)
        let zero = op64(0)
        @Expect(ov64(one, zero, { x, y => x / y }).startsWith("AE:") && ov64(one, zero, { x, y => x / y }).contains("Divided by zero"), true)
        @Expect(ov64(one, zero, { x, y => x % y }).startsWith("AE:"), true)
    }

    @TestCase
    func divMinNegOneThrowsOverflow(): Unit {
        let imin = op64(-9223372036854775808)
        @Expect(ov64(imin, -1, { x, y => x / y }).startsWith("OV:"), true)
    }

    @TestCase
    func truncTowardZeroAndModSign(): Unit {
        @Expect(-7 / 2, -3)
        @Expect(7 / -2, -3)
        @Expect(-7 / -2, 3)
        @Expect(-7 % 2, -1)
        @Expect(7 % -2, 1)
        @Expect(-7 % -2, -1)
    }

    @TestCase
    func narrowingIsChecked(): Unit {
        let n300 = op64(300)
        let nNeg = op64(-1)
        let imax = op64(9223372036854775807)
        @AssertThrows[OverflowException](toI8(n300))
        @AssertThrows[OverflowException](toU8(nNeg))
        @AssertThrows[OverflowException](toI32(imax))
        @AssertThrows[OverflowException](toU64(nNeg))
        @AssertThrows[OverflowException](toI8f(opf(1.0e30)))
    }

    @TestCase
    func floatToIntTruncatesTowardZero(): Unit {
        @Expect(Int64(opf(3.99)), 3)
        @Expect(Int64(opf(-3.99)), -3)
    }

    @TestCase
    func literalBounds(): Unit {
        @Expect(9223372036854775807, Int64.Max)
        @Expect(-9223372036854775808, Int64.Min)
        @Expect(0x7FFF_FFFF_FFFF_FFFF, Int64.Max)
        @Expect(0b101, 5)
        @Expect(0o17, 15)
        @Expect(UInt64.Max, 18446744073709551615)
    }
}
