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
public class Test_math_rotate_Int_08 {
    @TestCase
    func case01(): Unit {

            // Scenario: public func rotate(num: Int8, d: Int8): Int8
        @Expect(rotate(Int8(-64), Int8(-9)), Int8(96))
        @Expect(rotate(Int8(-64), Int8(9)), Int8(-127))
            // Scenario: public func rotate(num: Int16, d: Int8): Int16
        @Expect(rotate(Int16(-32367), Int8(-17)), Int16(-16184))
        @Expect(rotate(Int16(-32367), Int8(17)), Int16(803))
            // Scenario: public func rotate(num: Int32, d: Int8): Int32
        @Expect(rotate(Int32(-1073741824), Int8(-33)), Int32(1610612736))
        @Expect(rotate(Int32(-1073741824), Int8(33)), Int32(-2147483647))
            // Scenario: public func rotate(num: Int64, d: Int8): Int64
        @Expect(rotate(Int64(4611686018427387904), Int8(-65)), Int64(2305843009213693952))
        @Expect(rotate(Int64(0b0100000000000000000000000000000000000000000000000000000000000000), Int8(-65)), Int64(2305843009213693952))
        @Expect(rotate(Int64(4611686018427387904), Int8(65)), Int64(-9223372036854775808))
        @Expect(rotate(Int64(0b0100000000000000000000000000000000000000000000000000000000000000), Int8(65)), Int64(-9223372036854775808))
    }
}
