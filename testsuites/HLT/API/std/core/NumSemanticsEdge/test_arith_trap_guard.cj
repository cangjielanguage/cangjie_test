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

func opI64(a: Int64, b: Int64, opf: (Int64, Int64) -> Int64): String {
    try {
        return "OK ${opf(a, b)}"
    } catch (e: OverflowException) {
        return "OV"
    } catch (e: ArithmeticException) {
        return "AE"
    } catch (e: Exception) {
        return "EX"
    }
}

func opU64(a: UInt64, b: UInt64, opf: (UInt64, UInt64) -> UInt64): String {
    try {
        let _ = opf(a, b)
        return "OK"
    } catch (e: OverflowException) {
        return "OV"
    } catch (e: Exception) {
        return "EX"
    }
}

func opI8(a: Int8, b: Int8, opf: (Int8, Int8) -> Int8): String {
    try {
        return "OK ${opf(a, b)}"
    } catch (e: OverflowException) {
        return "OV"
    } catch (e: Exception) {
        return "EX"
    }
}

@Test
class TestArithTrapGuard {
    @TestCase
    func minDividedByNegOneGuarded(): Unit {
        @Expect(opI64(Int64.Min, -1, { a, b => a / b }), "OV")
        @Expect(opI64(0, 0, { a, b => Int64(Int32.Min / (-1i32)) }), "OV")
        @Expect(opI64(0, 0, { a, b => Int64(Int16.Min / (-1i16)) }), "OV")
        @Expect(opI64(0, 0, { a, b => Int64(Int8.Min / (-1i8)) }), "OV")
        @Expect(opI64(Int64.Min, 0, { a, b => -a }), "OV")
    }

    @TestCase
    func minModuloNegOneIsZero(): Unit {
        @Expect(opI64(Int64.Min, -1, { a, b => a % b }), "OK 0")
        @Expect(opI64(Int64.Min, 1, { a, b => a % b }), "OK 0")
        @Expect(opI64(Int64.Min, 1, { a, b => a / b }), "OK -9223372036854775808")
    }

    @TestCase
    func negativeDivModTruncatesTowardZero(): Unit {
        @Expect(opI64(-7, 3, { a, b => a / b }), "OK -2")
        @Expect(opI64(7, -3, { a, b => a / b }), "OK -2")
        @Expect(opI64(-7, 3, { a, b => a % b }), "OK -1")
        @Expect(opI64(7, -3, { a, b => a % b }), "OK 1")
        @Expect(opI64(-9, 3, { a, b => a / b }), "OK -3")
    }

    @TestCase
    func uintArithmeticIsCheckedToo(): Unit {
        @Expect(opU64(0u64, 1u64, { a, b => a - b }), "OV")
        @Expect(opU64(UInt64.Max, 1u64, { a, b => a + b }), "OV")
        @Expect(opU64(5u64, 10u64, { a, b => a - b }), "OV")
        @Expect(opI8(-128i8, 1i8, { a, b => a - b }), "OV")
        @Expect(opI8(127i8, 2i8, { a, b => a * b }), "OV")
    }

    @TestCase
    func shiftSemantics(): Unit {
        @Expect(opI64(1, 64, { a, b => a << b }), "AE")
        @Expect(opI64(1, -1, { a, b => a << b }), "AE")
        @Expect(opI64(1, 63, { a, b => a << b }), "OK -9223372036854775808")
        @Expect(opI8(1i8, 7i8, { a, b => a << b }), "OK -128")
        @Expect(opI64(-1, 1, { a, b => a >> b }), "OK -1")
        @Expect(opI64(Int64.Min, 63, { a, b => a >> b }), "OK -1")
        @Expect(opI8(1i8, 8i8, { a, b => a << b }), "EX")
    }

    @TestCase
    func divModZeroRegression(): Unit {
        @Expect(opI64(1, 0, { a, b => a / b }) == "AE" || opI64(1, 0, { a, b => a / b }) == "EX", true)
        @Expect(opI64(1, 0, { a, b => a % b }) == "AE" || opI64(1, 0, { a, b => a % b }) == "EX", true)
    }
}
