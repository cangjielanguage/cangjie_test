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
public class Test_math_countOne_02_n {
    @TestCase
    func case01(): Unit {

        var m81: Int8 = 0b1100100
        var n81: Int16 = 0b111111111110111
        var g81: Int32 = 0b1111110111101111111011111111011
        var f81: Int64 = 0b111111111111111111101111111011111111011111101111110111111101111
            // Scenario: 不连续1计算1的个数
        //不连续多个1
        @Expect(countOnes(m81), 3)
        @Expect(countOnes(n81), 14)
        @Expect(countOnes(g81), 27)
        @Expect(countOnes(f81), 57)
        var m83: Int8 = 0b00011111
        var n83: Int16 = 0b0000000000011111
        var g83: Int32 = 0b00000000000000000000000000011111
        var f83: Int64 = 0b00000000000000000000000000000000000000000000000000011111
            // Scenario: 连续1计算1的个数
        //不连续多个1
        @Expect(countOnes(m83), 5)
        @Expect(countOnes(n83), 5)
        @Expect(countOnes(g83), 5)
        @Expect(countOnes(f83), 5)
        var m85: Int8 = 0b01111111
        var n85: Int16 = 0b0111111111111111
        var g85: Int32 = 0b01111111111111111111111111111111
        var f85: Int64 = 0b0111111111111111111111111111111111111111111111111111111111111111
            // Scenario: 正数边界值
        //不连续多个1
        @Expect(countOnes(m85), 7)
        @Expect(countOnes(n85), 15)
        @Expect(countOnes(g85), 31)
        @Expect(countOnes(f85), 63)
    }
}
