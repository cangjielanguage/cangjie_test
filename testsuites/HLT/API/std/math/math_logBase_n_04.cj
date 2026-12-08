/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 * 
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 1
// DEPENDENCE: common.cj
// EXEC: %compiler %cmp_opt %f common.cj %cmp_utest_opt -o %output
// RUN-EXEC: %run %run_opt %output %run_utest_opt %run_args
import std.math.*
import std.unittest.*
import std.unittest.testmacro.*
@Test
public class Test_math_logBase_n_04 {
    @TestCase
    func case01(): Unit {

            // Scenario: public func logBase(x: Float16, y: Float16): Float16
        @Expect(logBase(nan16, Float16(5)).isNaN(), true)
        @Expect(logBase(Float16(5), nan16).isNaN(), true)
        @Expect(logBase(nan16, nan16).isNaN(), true)
            // Scenario: public func logBase(x: Float32, y: Float32): Float32
        @Expect(logBase(nan32, Float32(5)).isNaN(), true)
        @Expect(logBase(Float32(5), nan32).isNaN(), true)
        @Expect(logBase(nan32, nan32).isNaN(), true)
            // Scenario: public func logBase(x: Float64, y: Float64): Float64
        @Expect(logBase(nan64, Float64(5)).isNaN(), true)
        @Expect(logBase(Float64(5), nan64).isNaN(), true)
        @Expect(logBase(nan64, nan64).isNaN(), true)
    }
}
