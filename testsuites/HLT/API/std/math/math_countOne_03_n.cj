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
public class Test_math_countOne_03_n {
    @TestCase
    func case01(): Unit {

        var m82: Int8 = -5
        var n82: Int16 = -5
        var g82: Int32 = -5
        var f82: Int64 = -5
            // Scenario: 不连续1计算1的个数
        //不连续多个1
        @Expect(countOnes(m82), 7)
        @Expect(countOnes(n82), 15)
        @Expect(countOnes(g82), 31)
        @Expect(countOnes(f82), 63)
        var m84: Int8 = 31
        var n84: Int16 = 31
        var g84: Int32 = 31
        var f84: Int64 = 31
            // Scenario: 连续1计算1的个数
        //不连续多个1
        @Expect(countOnes(m84), 5)
        @Expect(countOnes(n84), 5)
        @Expect(countOnes(g84), 5)
        @Expect(countOnes(f84), 5)
        var m85: Int8 = -128
        var m86: Int8 = 127
        var n85: Int16 = -32768
        var n86: Int16 = 32767
        var g85: Int32 = -2147483648
        var g86: Int32 = 2147483647
        var f85: Int64 = -9223372036854775808
        var f86: Int64 = 9223372036854775807
            // Scenario: 边界值
        //不连续多个1
        @Expect(countOnes(m85), 1)
        @Expect(countOnes(m86), 7)
        @Expect(countOnes(n85), 1)
        @Expect(countOnes(n86), 15)
        @Expect(countOnes(g85), 1)
        @Expect(countOnes(g86), 31)
        @Expect(countOnes(f85), 1)
        @Expect(countOnes(f86), 63)
    }
}
