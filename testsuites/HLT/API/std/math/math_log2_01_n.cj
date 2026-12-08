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
public class Test_math_log2_01_n {
    @TestCase
    func case01(): Unit {

            // Scenario: public func log2(x: float16) : float16
        @Expect(log2(Float16(0.5)), Float16(-1), delta: Float16(0.001))
        @Expect(log2(Float16(1)), Float16(0), delta: Float16(0.001))
        @Expect(log2(-(-Float16(1))), Float16(0), delta: Float16(0.001))
        @Expect(log2(inf16), inf16)
        @Expect(log2(Float16(-0)), -inf16)
        @Expect(log2(Float16(0)), -inf16)
            // Scenario: public func log2(x: float32) : float32
        @Expect(log2(Float32(0.5)), Float32(-1), delta: Float32(0.001))
        @Expect(log2(Float32(1)), Float32(0), delta: Float32(0.001))
        @Expect(log2(-(-Float32(1))), Float32(0), delta: Float32(0.001))
        @Expect(log2(inf32), inf32)
        @Expect(log2(Float32(-0)), -inf32)
        @Expect(log2(Float32(0)), -inf32)
            // Scenario: public func log2(x: float64) : float64
        @Expect(log2(Float64(0.5)), Float64(-1), delta: Float64(0.001))
        @Expect(log2(Float64(1)), Float64(0), delta: Float64(0.001))
        @Expect(log2(-(-Float64(1))), Float64(0), delta: Float64(0.001))
        @Expect(log2(inf64), inf64)
        @Expect(log2(Float64(-0)), -inf64)
        @Expect(log2(Float64(0)), -inf64)
            // Scenario: 入参是nan
        @Expect(log2(nan16).isNaN(), true)
        @Expect(log2(-nan16).isNaN(), true)
        @Expect(log2(nan32).isNaN(), true)
        @Expect(log2(-nan32).isNaN(), true)
        @Expect(log2(nan64).isNaN(), true)
        @Expect(log2(-nan64).isNaN(), true)
            // Scenario: 入参 < 0
        @Expect(log2(Float16(-1)).isNaN(), true)
        @Expect(log2(Float32(-1)).isNaN(), true)
        @Expect(log2(Float64(-1)).isNaN(), true)
        @Expect(log2(-inf16).isNaN(), true)
        @Expect(log2(-inf32).isNaN(), true)
        @Expect(log2(-inf64).isNaN(), true)
    }
}
