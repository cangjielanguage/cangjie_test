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
public class Test_math_gamma_02_n {
    @TestCase
    func case01(): Unit {

            // Scenario: public func gamma(x: float16) : float16
        //x为负数
        @Expect(gamma(Float16(-10.25)), Float16(-0.000001), delta: Float16(0.0001))
        //x为正数
        @Expect(gamma(Float16(10.25)).isInf(), true)
        @Expect(gamma(inf16), inf16)
            // Scenario: public func gamma(x: float32) : float32
        //x为负数
        //报错
        @Expect(gamma(Float32(-10.25)), Float32(-0.000001), delta: Float32(0.0001))
        //x为正数
        @Expect(gamma(Float32(10.25)), Float32(639232.625), delta: Float32(0.125))
        @Expect(gamma(inf32), inf32)
        var x64: Float64 = 639232.598780
            // Scenario: public func gamma(x: float64) : float64
        //x为负数
        @Expect(gamma(Float64(-10.25)), Float64(-0.000001), delta: Float64(0.0001))
        //x为正数
        @Expect(gamma(Float64(10.25)), x64, delta: Float64(0.0001))
        @Expect(gamma(inf64), inf64)
    }
}
