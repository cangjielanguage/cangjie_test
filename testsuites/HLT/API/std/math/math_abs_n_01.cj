/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 * 
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0

// EXEC: %compiler %cmp_opt %f %cmp_utest_opt -o %output
// RUN-EXEC: %run %run_opt %output %run_utest_opt %run_args
import std.math.*
import std.unittest.*
import std.unittest.testmacro.*
@Test
public class Test_math_abs_n_01 {
    @TestCase
    func case01(): Unit {

        var count = 0

        try {
            abs(Int8(-128))
        } catch (e: OverflowException) {
            count++
        } //x: Int8 = -128(min)
            // Scenario: abs()入参是Int8
        @Expect(abs(Int8(-127)), Int8(127))
        @Expect(abs(Int8(-68)), Int8(68))
        @Expect(abs(Int8(-0)), Int8(0))
        @Expect(abs(Int8(0)), Int8(0))
        @Expect(abs(Int8(23)), Int8(23))
        @Expect(abs(Int8(126)), Int8(126))
        @Expect(abs(Int8(127)), Int8(127))
        try {
            abs(Int16(-32768))
        } catch (e: OverflowException) {
            count++
        } //x: Int16 = -32768(min)
            // Scenario: abs()入参是Int16
        @Expect(abs(Int16(-32767)), Int16(32767))
        @Expect(abs(Int16(-956)), Int16(956))
        @Expect(abs(Int16(-0)), Int16(0))
        @Expect(abs(Int16(0)), Int16(0))
        @Expect(abs(Int16(745)), Int16(745))
        @Expect(abs(Int16(32766)), Int16(32766))
        @Expect(abs(Int16(32767)), Int16(32767))
        try {
            abs(Int32(-2147483648))
        } catch (e: OverflowException) {
            count++
        } //x: Int32 = -2147483648(min)
            // Scenario: abs()入参是Int32
        @Expect(abs(Int32(-2147483647)), Int32(2147483647))
        @Expect(abs(Int32(-68)), Int32(68))
        @Expect(abs(Int32(-0)), Int32(0))
        @Expect(abs(Int32(0)), Int32(0))
        @Expect(abs(Int32(23)), Int32(23))
        @Expect(abs(Int32(2147483646)), Int32(2147483646))
        @Expect(abs(Int32(2147483647)), Int32(2147483647))
        try {
            abs(Int64(-9223372036854775808))
        } catch (e: OverflowException) {
            count++
        } //x: Int64 = -9223372036854775808(min)
            // Scenario: abs()入参是Int64
        @Expect(abs(Int64(-9223372036854775807)), Int64(9223372036854775807))
        @Expect(abs(Int64(-956)), Int64(956))
        @Expect(abs(Int64(-0)), Int64(0))
        @Expect(abs(Int64(0)), Int64(0))
        @Expect(abs(Int64(745)), Int64(745))
        @Expect(abs(Int64(9223372036854775806)), Int64(9223372036854775806))
        @Expect(abs(Int64(9223372036854775807)), Int64(9223372036854775807))
    @Expect(count, 4)
    }
}
