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
public class Test_math_countOne_01_n {
    @TestCase
    func case01(): Unit {

        var m81: UInt8 = 0b01010110
        var m82: UInt8 = 86
        var n81: UInt16 = 0b0000000001010110
        var n82: UInt16 = 86
        var g81: UInt32 = 0b00000000000000000000000001010110
        var g82: UInt32 = 86
        var f81: UInt64 = 0b00000000000000000000000000000000000000000000000001010110
        var f82: UInt64 = 86
            // Scenario: 不连续1计算1的个数
        //不连续多个1
        @Expect(countOnes(m81), 4)
        @Expect(countOnes(m82), 4)
        @Expect(countOnes(n81), 4)
        @Expect(countOnes(n82), 4)
        @Expect(countOnes(g81), 4)
        @Expect(countOnes(g82), 4)
        @Expect(countOnes(f81), 4)
        @Expect(countOnes(f82), 4)

        var m83: UInt8 = 0b00011111
        var m84: UInt8 = 31
        var n83: UInt16 = 0b0000000000011111
        var n84: UInt16 = 31
        var g83: UInt32 = 0b00000000000000000000000000011111
        var g84: UInt32 = 31
        var f83: UInt64 = 0b00000000000000000000000000000000000000000000000000011111
        var f84: UInt64 = 31
            // Scenario: 连续1计算1的个数
        //不连续多个1
        @Expect(countOnes(m83), 5)
        @Expect(countOnes(m84), 5)
        @Expect(countOnes(n83), 5)
        @Expect(countOnes(n84), 5)
        @Expect(countOnes(g83), 5)
        @Expect(countOnes(g84), 5)
        @Expect(countOnes(f83), 5)
        @Expect(countOnes(f84), 5)
        var m85: UInt8 = 0b11111111
        var m86: UInt8 = 255
        var n85: UInt16 = 0b1111111111111111
        var n86: UInt16 = 65535
        var g85: UInt32 = 0b11111111111111111111111111111111
        var g86: UInt32 = 4294967295
        var f85: UInt64 = 0b01111111111111111111111111111111111111111111111111111111111111111
        var f86: UInt64 = 18446744073709551615
            // Scenario: 全1计算1的个数
        //不连续多个1
        @Expect(countOnes(m85), 8)
        @Expect(countOnes(m86), 8)
        @Expect(countOnes(n85), 16)
        @Expect(countOnes(n86), 16)
        @Expect(countOnes(g85), 32)
        @Expect(countOnes(g86), 32)
        @Expect(countOnes(f85), 64)
        @Expect(countOnes(f86), 64)

        var m87: UInt8 = 0b00000000
        var m88: UInt8 = 0
        var n87: UInt16 = 0b0000000000000000
        var n88: UInt16 = 0
        var g87: UInt32 = 0b00000000000000000000000000000000
        var g88: UInt32 = 0
        var f87: UInt64 = 0b0000000000000000000000000000000000000000000000000000000000000000
        var f88: UInt64 = 0
            // Scenario: 全0计算1的个数
        @Expect(countOnes(m87), 0)
        @Expect(countOnes(m88), 0)
        @Expect(countOnes(n87), 0)
        @Expect(countOnes(n88), 0)
        @Expect(countOnes(g87), 0)
        @Expect(countOnes(g88), 0)
        @Expect(countOnes(f87), 0)
        @Expect(countOnes(f88), 0)
    }
}
