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
public class Test_math_rotate_UInt_07 {
    @TestCase
    func case01(): Unit {

            // Scenario: public func rotate(num: UInt8, d: Int8): UInt8
        @Expect(rotate(UInt8(2), Int8(120)), UInt8(2))
        @Expect(rotate(UInt8(2), Int8(-128)), UInt8(2))
        @Expect(rotate(UInt8(2), Int8(64)), UInt8(2))
        @Expect(rotate(UInt8(2), Int8(-32)), UInt8(2))
            // Scenario: public func rotate(num: UInt16, d: Int8): UInt16
        @Expect(rotate(UInt16(2), Int8(112)), UInt16(2))
        @Expect(rotate(UInt16(2), Int8(-128)), UInt16(2))
        @Expect(rotate(UInt16(2), Int8(64)), UInt16(2))
        @Expect(rotate(UInt16(2), Int8(-32)), UInt16(2))
            // Scenario: public func rotate(num: UInt32, d: Int8): UInt32
        @Expect(rotate(UInt32(2), Int8(96)), UInt32(2))
        @Expect(rotate(UInt32(2), Int8(-128)), UInt32(2))
        @Expect(rotate(UInt32(2), Int8(64)), UInt32(2))
        @Expect(rotate(UInt32(2), Int8(-64)), UInt32(2))
            // Scenario: public func rotate(num: UInt64, d: Int8): UInt64
        @Expect(rotate(UInt64(2), Int8(64)), UInt64(2))
        @Expect(rotate(UInt64(2), Int8(-64)), UInt64(2))
        @Expect(rotate(UInt64(2), Int8(-128)), UInt64(2))
    }
}
