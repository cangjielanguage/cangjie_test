/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 * 
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 1

// EXEC: %compiler %cmp_opt %f %cmp_utest_opt -o %output
// RUN-EXEC: %run %run_opt %output %run_utest_opt %run_args
import std.math.*
import std.unittest.*
import std.unittest.testmacro.*
@Test
public class Test_math_leadingZeros_03_n {
    @TestCase
    func case01(): Unit {

            // Scenario: 连续0
        @Expect(leadingZeros(Int8(0b00011111)), 3)
        @Expect(leadingZeros(31), 59)
        @Expect(leadingZeros(Int16(0b0000000000011111)), 11)
        @Expect(leadingZeros(Int16(31)), 11)
        @Expect(leadingZeros(Int32(0b00000000000000000000000000011111)), 27)
        @Expect(leadingZeros(Int32(31)), 27)
        @Expect(leadingZeros(Int64(0b0000000000000000000000000000000000000000000000000000000000011111)), 59)
        @Expect(leadingZeros(Int64(31)), 59)
            // Scenario: 不连续0，不在首位
        @Expect(leadingZeros(Int8(-5)), 0)
        @Expect(leadingZeros(Int16(-5)), 0)
        @Expect(leadingZeros(Int32(-5)), 0)
        @Expect(leadingZeros(Int64(-5)), 0)
            // Scenario: 全0
        @Expect(leadingZeros(Int8(0b00000000)), 8)
        @Expect(leadingZeros(0), 64)
        @Expect(leadingZeros(Int16(0b0000000000000000)), 16)
        @Expect(leadingZeros(Int16(0)), 16)
        @Expect(leadingZeros(Int32(0b00000000000000000000000000000000)), 32)
        @Expect(leadingZeros(Int32(0)), 32)
        @Expect(leadingZeros(Int64(0b0000000000000000000000000000000000000000000000000000000000000000)), 64)
        @Expect(leadingZeros(Int64(0)), 64)
            // Scenario: 全1
        @Expect(leadingZeros(Int16(-1)), 0)
        @Expect(leadingZeros(Int32(-1)), 0)
        @Expect(leadingZeros(Int64(-1)), 0)
    }
}
