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
public class Test_math_maxNaN_03_f {
    @TestCase
    func case01(): Unit {

        var x_F641 = Float64(1.0)
        var y_F641 = Float64(8.0)
            // Scenario: 入参是nan
        @Expect(Float64.max(nan64, nan64).isNaN(), true)
        @Expect(Float64.max(x_F641, nan64).isNaN(), true)
        @Expect(Float64.max(nan64, y_F641).isNaN(), true)
            // Scenario: 入参不是nan,inf
        //正数和正数比较
        @Expect(Float64.max(Float64(5.698754), Float64(8.198754)), Float64(8.198754))
        //顺序
        @Expect(Float64.max(Float64(8.198754), Float64(5.698754)), Float64(8.198754))
        //相等的两个数返回较小值
        @Expect(Float64.max(Float64(8.198754), Float64(8.198754)), Float64(8.198754))
        //负数和负数
        @Expect(Float64.max(Float64(-5.698754), Float64(-8.198754)), Float64(-5.698754))
        //正数和负数
        @Expect(Float64.max(Float64(5.698754), Float64(-8.198754)), Float64(5.698754))
        //0和一个数比较
        @Expect(Float64.max(Float64(0), Float64(8.198754)), Float64(8.198754))
        @Expect(Float64.max(Float64(15), Float64(0)), Float64(15))
            // Scenario: 入参不是inf
        @Expect(Float64.max(inf64, Float64(5)), inf64)
        @Expect(Float64.max(Float64(5), inf64), inf64)
        @Expect(Float64.max(-inf64, Float64(5)), Float64(5), delta: Float64(0.0001))
        @Expect(Float64.max(Float64(5), -inf64), Float64(5), delta: Float64(0.0001))
        @Expect(Float64.max(inf64, inf64), inf64)
        @Expect(Float64.max(-inf64, inf64), inf64)
    }
}
