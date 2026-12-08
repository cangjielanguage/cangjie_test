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
public class Test_math_logBase_n_01 {
    @TestCase
    func case01(): Unit {

            // Scenario: 入参是正数
        //x是正小数，y取正小数
        @Expect(logBase(Float16(2.718281), Float16(7.389056)), Float16(0.5), delta: Float16(0.15))
        //x是正小数，y取正整数
        @Expect(logBase(Float16(2.718281), Float16(4)), Float16(0.721348), delta: Float16(0.15))
        //x是正整数，y取正小数
        @Expect(logBase(Float16(4), Float16(2.718281)), Float16(1.386294), delta: Float16(0.15))
        //x是正整数，y取正整数
        @Expect(logBase(Float16(2), Float16(2)), Float16(1), delta: Float16(0.001))
            // Scenario: 入参存在一个是inf16
        @Expect(logBase(inf16, Float16(7.389056)), inf16)
        @Expect(logBase(Float16(2.718281), inf16), Float16(0), delta: Float16(0.15))
            // Scenario: 入参两个都是inf
        @Expect(logBase(inf16, inf16).isNaN(), true)
    }
}
