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
public class Test_math_logBase_n_02 {
    @TestCase
    func case01(): Unit {

            // Scenario: 入参是正数
        //x是正小数，y取正小数
        @Expect(logBase(Float32(2.718281), Float32(7.389056)), Float32(0.5), delta: Float32(0.001))
        //x是正小数，y取正整数
        @Expect(logBase(Float32(2.718281), Float32(4)), Float32(0.721348), delta: Float32(0.001))
        //x是正整数，y取正小数,
        @Expect(logBase(Float32(4), Float32(2.718281)), Float32(1.386294), delta: Float32(0.001))
        //x是正整数，y取正整数
        @Expect(logBase(Float32(2), Float32(2)), Float32(1), delta: Float32(0.001))
            // Scenario: 入参存在一个是inf32
        @Expect(logBase(inf32, Float32(7.389056)), inf32)
        @Expect(logBase(Float32(2.718281), inf32), Float32(0), delta: Float32(0.15))
            // Scenario: 入参两个都是inf
        @Expect(logBase(inf32, inf32).isNaN(), true)
    }
}
