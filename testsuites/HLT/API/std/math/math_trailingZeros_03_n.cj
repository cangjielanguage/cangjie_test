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
public class Test_math_trailingZeros_03_n {
    @TestCase
    func case01(): Unit {

            // Scenario: 尾部连续0
        @Expect(trailingZeros(Int8(0b01010000)), 4)
        @Expect(trailingZeros(80), 4)
        @Expect(trailingZeros(Int16(0b0000000001010000)), 4)
        @Expect(trailingZeros(Int16(80)), 4)
        @Expect(trailingZeros(Int32(0b00000000000000000000000001010000)), 4)
        @Expect(trailingZeros(Int32(80)), 4)
        @Expect(trailingZeros(Int64(0b0000000000000000000000000000000000000000000000000000000001010000)), 4)
        @Expect(trailingZeros(Int64(80)), 4)
            // Scenario: 尾部不含0
        @Expect(trailingZeros(Int8(0b01111011)), 0)
        @Expect(trailingZeros(Int8(-5)), 0)
        @Expect(trailingZeros(Int16(0b0111111111111011)), 0)
        @Expect(trailingZeros(Int16(-5)), 0)
        @Expect(trailingZeros(Int32(0b0111111111111111111111111111011)), 0)
        @Expect(trailingZeros(Int32(-5)), 0)
        @Expect(trailingZeros(Int64(0b0111111111111111111111111111111111111111111111111111111111111011)), 0)
        @Expect(trailingZeros(Int64(-5)), 0)
            // Scenario: 全0
        @Expect(trailingZeros(Int8(0b00000000)), 8)
        @Expect(trailingZeros(0), 64)
        @Expect(trailingZeros(Int16(0b0000000000000000)), 16)
        @Expect(trailingZeros(Int16(0)), 16)
        @Expect(trailingZeros(Int32(0b00000000000000000000000000000000)), 32)
        @Expect(trailingZeros(Int32(0)), 32)
        @Expect(trailingZeros(Int64(0b0000000000000000000000000000000000000000000000000000000000000000)), 64)
        @Expect(trailingZeros(Int64(0)), 64)
            // Scenario: 全1
        @Expect(trailingZeros(Int8(-1)), 0)
        @Expect(trailingZeros(Int16(-1)), 0)
        @Expect(trailingZeros(Int32(-1)), 0)
        @Expect(trailingZeros(Int64(-1)), 0)
    }
}
