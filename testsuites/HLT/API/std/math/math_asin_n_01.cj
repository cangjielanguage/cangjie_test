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
public class Test_math_asin_n_01 {
    @TestCase
    func case01(): Unit {

            // Scenario: asin()入参是Float16,且在定义域范围内，返回正常值
        @Expect(asin(Float16(-1)), Float16(-1.570312), delta: Float16(0.0001))
        //x为负数
        //x为正数
        @Expect(asin(Float16(1)), Float16(1.570312), delta: Float16(0.0001))
            // Scenario: asin()入参是Float32,且在定义域范围内，返回正常值
        @Expect(asin(Float32(-1)), Float32(-1.570796), delta: Float32(0.0001))
        //x为负数
        //x为正数
        @Expect(asin(Float32(1)), Float32(1.570796), delta: Float32(0.0001))
            // Scenario: asin()入参是Float64,且在定义域范围内，返回正常值
        @Expect(asin(Float64(-1)), Float64(-1.570796), delta: Float64(0.0001))
        //x为负数
        //x为正数
        @Expect(asin(Float64(1)), Float64(1.570796), delta: Float64(0.0001))
            // Scenario: asin()入参是nan,返回为nan
        @Expect(asin(nan16).isNaN(), true)
        @Expect(asin(-nan16).isNaN(), true)
        @Expect(asin(nan32).isNaN(), true)
        @Expect(asin(-nan32).isNaN(), true)
        @Expect(asin(nan64).isNaN(), true)
        @Expect(asin(-nan64).isNaN(), true)
    }
}
