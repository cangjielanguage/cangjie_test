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
public class Test_math_maxNaN_02_f {
    @TestCase
    func case01(): Unit {

        var x_F321 = Float32(1.0)
        var y_F321 = Float32(8.0)
            // Scenario: 入参是nan
        @Expect(Float32.max(nan32, nan32).isNaN(), true)
        @Expect(Float32.max(x_F321, nan32).isNaN(), true)
        @Expect(Float32.max(nan32, y_F321).isNaN(), true)
            // Scenario: 入参不是nan，inf
        //正数和正数比较
        @Expect(Float32.max(Float32(5.698754), Float32(8.198754)), Float32(8.198754))
        //顺序
        @Expect(Float32.max(Float32(8.198754), Float32(5.698754)), Float32(8.198754))
        //相等的两个数返回较小值
        @Expect(Float32.max(Float32(8.198754), Float32(8.198754)), Float32(8.198754))
        //负数和负数
        @Expect(Float32.max(Float32(-5.698754), Float32(-8.198754)), Float32(-5.698754))
        //正数和负数
        @Expect(Float32.max(Float32(5.698754), Float32(-8.198754)), Float32(5.698754))
        //0和一个数比较
        @Expect(Float32.max(Float32(0), Float32(8.198754)), Float32(8.198754))
        @Expect(Float32.max(Float32(15), Float32(0)), Float32(15))
            // Scenario: 入参是inf
        @Expect(Float32.max(inf32, Float32(5)), inf32)
        @Expect(Float32.max(Float32(5), inf32), inf32)
        @Expect(Float32.max(-inf32, Float32(5)), Float32(5), delta: Float32(0.0001))
        @Expect(Float32.max(Float32(5), -inf32), Float32(5), delta: Float32(0.0001))
        @Expect(Float32.max(inf32, inf32), inf32)
        @Expect(Float32.max(-inf32, inf32), inf32)
    }
}
