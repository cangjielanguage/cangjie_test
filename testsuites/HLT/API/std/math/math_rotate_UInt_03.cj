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
public class Test_math_rotate_UInt_03 {
    @TestCase
    func case01(): Unit {

            // Scenario: public func rotate(num: UInt8, d: Int8): UInt8
        @Expect(rotate(UInt8(0), Int8(-1)), UInt8(0))
        @Expect(rotate(UInt8(0b00000000), Int8(-1)), UInt8(0))
        @Expect(rotate(UInt8(0), Int8(1)), UInt8(0))
        @Expect(rotate(UInt8(0b00000000), Int8(1)), UInt8(0))
            // Scenario: public func rotate(num: UInt16, d: Int8): UInt16
        @Expect(rotate(UInt16(0), Int8(-1)), UInt16(0))
        @Expect(rotate(UInt16(0b0000000000000000), Int8(-1)), UInt16(0))
        @Expect(rotate(UInt16(0), Int8(1)), UInt16(0))
        @Expect(rotate(UInt16(0b0000000000000000), Int8(1)), UInt16(0))
            // Scenario: public func rotate(num: UInt32, d: Int8): UInt32
        @Expect(rotate(UInt32(0), Int8(-1)), UInt32(0))
        @Expect(rotate(UInt32(0b00000000000000000000000000000000), Int8(-1)), UInt32(0))
        @Expect(rotate(UInt32(0), Int8(1)), UInt32(0))
        @Expect(rotate(UInt32(0b00000000000000000000000000000000), Int8(1)), UInt32(0))
            // Scenario: public func rotate(num: UInt64, d: Int8): UInt64
        @Expect(rotate(UInt64(0), Int8(-1)), UInt64(0))
        @Expect(rotate(UInt64(0b0000000000000000000000000000000000000000000000000000000000000000), Int8(-1)), UInt64(0))
        @Expect(rotate(UInt64(0), Int8(1)), UInt64(0))
        @Expect(rotate(UInt64(0b0000000000000000000000000000000000000000000000000000000000000000), Int8(1)), UInt64(0))
    }
}
