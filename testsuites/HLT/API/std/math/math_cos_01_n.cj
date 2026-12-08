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
public class Test_math_cos_01_n {
    @TestCase
    func case01(): Unit {

            // Scenario: public func cos(x: Float16): Float16
        @Expect(cos(Float16(-1.57)), Float16(0.000796), delta: Float16(0.001))
        @Expect(cos(Float16(1.57)), Float16(0.000796), delta: Float16(0.001))
        @Expect(cos(Float16(0)), Float16(1), delta: Float16(0.001))
            // Scenario: public func cos(x: Float32): Float32
        @Expect(cos(Float32(-1.57)), Float32(0.000796), delta: Float32(0.0001))
        @Expect(cos(Float32(1.57)), Float32(0.000796), delta: Float32(0.0001))
        @Expect(cos(Float32(0)), Float32(1), delta: Float32(0.001))
            // Scenario: public func cos(x: Float64): Float64
        @Expect(cos(Float64(-1.57)), Float64(0.000796), delta: Float64(0.0001))
        @Expect(cos(Float64(1.57)), Float64(0.000796), delta: Float64(0.0001))
        @Expect(cos(Float64(0)), Float64(1), delta: Float64(0.001))
            // Scenario: 入参是inf
        @Expect(cos(inf16).isNaN(), true)
        @Expect(cos(-inf16).isNaN(), true)
        @Expect(cos(inf32).isNaN(), true)
        @Expect(cos(-inf32).isNaN(), true)
        @Expect(cos(inf64).isNaN(), true)
        @Expect(cos(-inf64).isNaN(), true)
            // Scenario: 入参是nan
        @Expect(cos(nan16).isNaN(), true)
        @Expect(cos(-nan16).isNaN(), true)
        @Expect(cos(nan32).isNaN(), true)
        @Expect(cos(-nan32).isNaN(), true)
        @Expect(cos(nan64).isNaN(), true)
        @Expect(cos(-nan64).isNaN(), true)
    }
}
