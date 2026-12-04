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
public class Test_math_exp_01_n {
    @TestCase
    func case01(): Unit {

            // Scenario: public func exp(a: float16): float16
        @Expect(exp(Float16(0.0)), Float16(1), delta: Float16(0.0001))
        @Expect(exp(Float16(-0.0)), Float16(1), delta: Float16(0.0001))
        @Expect(exp(Float16(1)), Float16.GetE(), delta: Float16(0.0001))
        @Expect(exp(Float16(-1)), Float16(0.367879), delta: Float16(0.0001))
        @Expect(exp(-inf16), Float16(0), delta: Float16(0.0001))
        @Expect(exp(inf16), inf16)
            // Scenario: public func exp(a: float32): float32
        @Expect(exp(Float32(0)), Float32(1), delta: Float32(0.0001))
        @Expect(exp(Float32(-0)), Float32(1), delta: Float32(0.0001))
        @Expect(exp(Float32(1)), Float32.GetE(), delta: Float32(0.0001))
        @Expect(exp(Float32(-1)), Float32(0.367879), delta: Float32(0.0001))
        @Expect(exp(-inf32), Float32(0), delta: Float32(0.0001))
        @Expect(exp(inf32), inf32)
            // Scenario: public func exp(a: float64): float64
        @Expect(exp(Float64(0)), Float64(1), delta: Float64(0.0001))
        @Expect(exp(Float64(-0)), Float64(1), delta: Float64(0.0001))
        @Expect(exp(Float64(1)), Float64.GetE(), delta: Float64(0.0001))
        @Expect(exp(Float64(-1)), Float64(0.367879), delta: Float64(0.0001))
        @Expect(exp(-inf64), Float64(0), delta: Float64(0.0001))
        @Expect(exp(inf64), inf64)
            // Scenario: 入参是nan
        @Expect(exp(nan16).isNaN(), true)
        @Expect(exp(-nan16).isNaN(), true)
        @Expect(exp(nan32).isNaN(), true)
        @Expect(exp(-nan32).isNaN(), true)
        @Expect(exp(nan64).isNaN(), true)
        @Expect(exp(-nan64).isNaN(), true)
    }
}
