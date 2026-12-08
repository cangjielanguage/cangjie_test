/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 * 
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// DEPENDENCE: common.cj
// EXEC: %compiler %cmp_opt %f common.cj %cmp_utest_opt -o %output
// RUN-EXEC: %run %run_opt %output %run_utest_opt %run_args
import std.math.*
import std.unittest.*
import std.unittest.testmacro.*
@Test
public class Test_math_sin_02_Inf {
    @TestCase
    func case01(): Unit {

            // Scenario: public func sin(x: Float16): Float16
        @Expect(sin(inf16).isNaN(), true)
        @Expect(sin(-inf16).isNaN(), true)
            // Scenario: public func sin(x: Float32): Float32
        @Expect(sin(inf32).isNaN(), true)
        @Expect(sin(-inf32).isNaN(), true)
            // Scenario: public func sin(x: Float64): Float64
        @Expect(sin(inf64).isNaN(), true)
        @Expect(sin(-inf64).isNaN(), true)
    }
}
