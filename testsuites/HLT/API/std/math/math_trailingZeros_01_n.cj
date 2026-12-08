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
public class Test_math_trailingZeros_01_n {
    @TestCase
    func case01(): Unit {

            // Scenario: 尾部含0
        @Expect(trailingZeros(UInt8(0b01010000)), Int64(4))
        @Expect(trailingZeros(UInt8(80)), Int64(4))
        @Expect(trailingZeros(UInt16(0b0000000001010000)), Int64(4))
        @Expect(trailingZeros(UInt16(80)), Int64(4))
        @Expect(trailingZeros(UInt32(0b00000000000000000000000001010000)), Int64(4))
        @Expect(trailingZeros(UInt32(80)), Int64(4))
        @Expect(trailingZeros(UInt64(0b0000000000000000000000000000000000000000000000000000000001010000)), Int64(4))
        @Expect(trailingZeros(UInt64(80)), Int64(4))
            // Scenario: 尾部不含0
        @Expect(trailingZeros(UInt8(0b01010111)), Int64(0))
        @Expect(trailingZeros(UInt8(87)), Int64(0))
        @Expect(trailingZeros(UInt16(0b0000000001010111)), Int64(0))
        @Expect(trailingZeros(UInt16(87)), Int64(0))
        @Expect(trailingZeros(UInt32(0b00000000000000000000000001010111)), Int64(0))
        @Expect(trailingZeros(UInt32(87)), Int64(0))
        @Expect(trailingZeros(UInt64(0b0000000000000000000000000000000000000000000000000000000001010111)), Int64(0))
        @Expect(trailingZeros(UInt64(87)), Int64(0))
            // Scenario: 全0
        @Expect(trailingZeros(UInt8(0b00000000)), Int64(8))
        @Expect(trailingZeros(UInt8(0)), Int64(8))
        @Expect(trailingZeros(UInt16(0b0000000000000000)), Int64(16))
        @Expect(trailingZeros(UInt16(0)), Int64(16))
        @Expect(trailingZeros(UInt32(0b00000000000000000000000000000000)), Int64(32))
        @Expect(trailingZeros(UInt32(0)), Int64(32))
        @Expect(trailingZeros(UInt64(0b0000000000000000000000000000000000000000000000000000000000000000)), Int64(64))
        @Expect(trailingZeros(UInt64(0)), Int64(64))
        var m: UInt64 = 0b1111111111111111111111111111111111111111111111111111111111111111
        var n: UInt64 = 18446744073709551615
            // Scenario: 全1
        @Expect(trailingZeros(UInt8(0b11111111)), Int64(0))
        @Expect(trailingZeros(UInt8(255)), Int64(0))
        @Expect(trailingZeros(UInt16(0b1111111111111111)), Int64(0))
        @Expect(trailingZeros(UInt16(65535)), Int64(0))
        @Expect(trailingZeros(UInt32(0b11111111111111111111111111111111)), Int64(0))
        @Expect(trailingZeros(UInt32(4294967295)), Int64(0))
        @Expect(trailingZeros(m), Int64(0))
        @Expect(trailingZeros(n), Int64(0))
    }
}
