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
public class Test_math_pow_03_n {
    @TestCase
    func case01(): Unit {

            // Scenario: base是正小数,exponent是整数，小数
        @Expect(pow(Float64(2.2), Float64(2.2)), Float64(5.666695), delta: Float64(0.001))
        @Expect(pow(Float64(2.2), Float64(2)), Float64(4.84), delta: Float64(0.001))
        @Expect(pow(Float64(2.2), Float64(-2.2)), Float64(0.176470), delta: Float64(0.001))
        @Expect(pow(Float64(2.2), Float64(-2)), Float64(0.206611), delta: Float64(0.001))
        @Expect(pow(Float64(2.2), -inf64), Float64(0), delta: Float64(0.001))
        @Expect(pow(-inf64, -inf64), Float64(0), delta: Float64(0.001))
        @Expect(pow(inf64, -inf64), Float64(0), delta: Float64(0.001))
            // Scenario: base是正整数,exponent是整数，小数
        @Expect(pow(Float64(2), Float64(2.2)), Float64(4.594793), delta: Float64(0.001))
        @Expect(pow(Float64(2), Float64(2)), Float64(4), delta: Float64(0.001))
        @Expect(pow(Float64(2), Float64(-2.2)), Float64(0.217637), delta: Float64(0.001))
        @Expect(pow(Float64(2), Float64(-2)), Float64(0.25), delta: Float64(0.001))
            // Scenario: base是负小数,exponent是整数
        @Expect(pow(Float64(-2.2), Float64(2)), Float64(4.84), delta: Float64(0.001))
        @Expect(pow(Float64(-2.2), Float64(-2)), Float64(0.206611), delta: Float64(0.001))

            // Scenario: base是负整数,exponent是整数
        @Expect(pow(Float64(-2), Float64(2)), Float64(4), delta: Float64(0.001))
        @Expect(pow(Float64(-2), Float64(-2)), Float64(0.25), delta: Float64(0.001))

            // Scenario: 特殊值：base=0，exponent是正整数
        @Expect(pow(Float64(-0), Float64(2)), Float64(0), delta: Float64(0.001))
        @Expect(pow(Float64(0), Float64(2)), Float64(0), delta: Float64(0.001))

            // Scenario: 特殊值：base=0,exponent是负整数
        @Expect(pow(Float64(0), Float64(-2)).isInf(), true)
        @Expect(pow(Float64(-0), Float64(-2)).isInf(), true)
    }
}
