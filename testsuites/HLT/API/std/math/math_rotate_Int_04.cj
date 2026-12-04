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
public class Test_math_rotate_Int_04 {
    @TestCase
    func case01(): Unit {

            // Scenario: public func rotate(num: Int8, d: Int8): Int8
        @Expect(rotate(Int8(-2), Int8(1)), Int8(-3))
        @Expect(rotate(Int8(-64), Int8(1)), Int8(-127))
            // Scenario: public func rotate(num: Int16, d: Int8): Int16
        @Expect(rotate(Int16(-2), Int8(1)), Int16(-3))
        @Expect(rotate(Int16(-32367), Int8(1)), Int16(803))
            // Scenario: public func rotate(num: Int32, d: Int8): Int32
        @Expect(rotate(Int32(-2), Int8(1)), Int32(-3))
        @Expect(rotate(Int32(-1073741824), Int8(1)), Int32(-2147483647))
            // Scenario: public func rotate(num: Int64, d: Int8): Int64
        @Expect(rotate(Int64(-2), Int8(1)), Int64(-3))
        @Expect(rotate(Int64(-4611686018427387904), Int8(1)), Int64(-9223372036854775807))
    }
}
