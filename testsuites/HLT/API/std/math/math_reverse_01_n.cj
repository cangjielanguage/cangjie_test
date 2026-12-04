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
public class Test_math_reverse_01_n {
    @TestCase
    func case01(): Unit {

            // Scenario: public func reverse(x: UInt8) : UInt8
        @Expect(reverse(UInt8(80)), UInt8(10))
            // Scenario: public func reverse(x: UInt16) : UInt16
        @Expect(reverse(UInt16(80)), UInt16(2560))
            // Scenario: public func reverse(x: UInt32) : UInt32
        @Expect(reverse(UInt32(80)), UInt32(167772160))
            // Scenario: public func reverse(x: UInt64) : UInt64
        @Expect(reverse(UInt64(80)), UInt64(720575940379279360))
    }
}
