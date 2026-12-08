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
public class Test_math_leadingZeros_01_n {
    @TestCase
    func case01(): Unit {

            // Scenario: 连续0
        @Expect(leadingZeros(UInt8(0b00011111)), Int64(3))
        @Expect(leadingZeros(UInt8(31)), Int64(3))
        @Expect(leadingZeros(UInt16(0b0000000000011111)), Int64(11))
        @Expect(leadingZeros(UInt16(31)), Int64(11))
        @Expect(leadingZeros(UInt32(0b00000000000000000000000000011111)), Int64(27))
        @Expect(leadingZeros(UInt32(31)), Int64(27))
        @Expect(leadingZeros(UInt64(0b0000000000000000000000000000000000000000000000000000000000011111)), Int64(59))
        @Expect(leadingZeros(UInt64(31)), Int64(59))
            // Scenario: 不连续0，不在首位,不计算
        @Expect(leadingZeros(UInt8(0b01010110)), Int64(1))
        @Expect(leadingZeros(UInt8(86)), Int64(1))
        @Expect(leadingZeros(UInt16(0b0000000001010110)), Int64(9))
        @Expect(leadingZeros(UInt16(86)), Int64(9))
        @Expect(leadingZeros(UInt32(0b00000000000000000000000001010110)), Int64(25))
        @Expect(leadingZeros(UInt32(86)), Int64(25))
        @Expect(leadingZeros(UInt64(0b0000000000000000000000000000000000000000000000000000000001010110)), Int64(57))
        @Expect(leadingZeros(UInt64(86)), Int64(57))
            // Scenario: 全0
        @Expect(leadingZeros(UInt8(0b00000000)), Int64(8))
        @Expect(leadingZeros(UInt8(0)), Int64(8))
        @Expect(leadingZeros(UInt16(0b0000000000000000)), Int64(16))
        @Expect(leadingZeros(UInt16(0)), Int64(16))
        @Expect(leadingZeros(UInt32(0b00000000000000000000000000000000)), Int64(32))
        @Expect(leadingZeros(UInt32(0)), Int64(32))
        @Expect(leadingZeros(UInt64(0b0000000000000000000000000000000000000000000000000000000000000000)), Int64(64))
        @Expect(leadingZeros(UInt64(0)), Int64(64))
        var m: UInt64 = 0b1111111111111111111111111111111111111111111111111111111111111111
        var n: UInt64 = 18446744073709551615
            // Scenario: 全1
        @Expect(leadingZeros(UInt8(0b11111111)), Int64(0))
        @Expect(leadingZeros(UInt8(255)), Int64(0))
        @Expect(leadingZeros(UInt16(0b1111111111111111)), Int64(0))
        @Expect(leadingZeros(UInt16(65535)), Int64(0))
        @Expect(leadingZeros(UInt32(0b11111111111111111111111111111111)), Int64(0))
        @Expect(leadingZeros(UInt32(4294967295)), Int64(0))
        @Expect(leadingZeros(m), Int64(0))
        @Expect(leadingZeros(n), Int64(0))
    }
}
