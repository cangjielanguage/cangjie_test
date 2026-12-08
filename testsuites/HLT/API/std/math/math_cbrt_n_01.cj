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
public class Test_math_cbrt_n_01 {
    @TestCase
    func case01(): Unit {

            // Scenario: cbrt()函数入参是Float16，返回值计算准确
        @Expect(cbrt(Float16(8.0)), Float16(2.0), delta: Float16(0.0001))
        //x为正整数，取得准确的立方根
        @Expect(cbrt(Float16(0.125)), Float16(0.5), delta: Float16(0.0001))
        //x为正小数，取得准确的立方根
        @Expect(cbrt(Float16(0)), Float16(0), delta: Float16(0.0001))
        //x=0:特殊值
        @Expect(cbrt(Float16(-0)), Float16(0), delta: Float16(0.0001))
        //x=-0：特殊值
        @Expect(cbrt(Float16(-8.0)), Float16(-2.0), delta: Float16(0.0001))
        //x为负整数，取得准确的立方根
        //x为负小数，取得准确的立方根
        @Expect(cbrt(Float16(-0.125)), Float16(-0.5), delta: Float16(0.0001))
            // Scenario: cbrt()函数入参是Float32，返回值计算准确
        @Expect(cbrt(Float32(8.0)), Float32(2.0), delta: Float32(0.0001))
        //x为正整数，取得准确的立方根
        @Expect(cbrt(Float32(0.125)), Float32(0.5), delta: Float32(0.0001))
        //x为正小数，取得准确的立方根
        @Expect(cbrt(Float32(0)), Float32(0), delta: Float32(0.0001))
        //x=0:特殊值
        @Expect(cbrt(Float32(-0)), Float32(0), delta: Float32(0.0001))
        //x=-0：特殊值
        @Expect(cbrt(Float32(-8.0)), Float32(-2.0), delta: Float32(0.0001))
        //x为负整数，取得准确的立方根
        //x为负小数，取得准确的立方根
        @Expect(cbrt(Float32(-0.125)), Float32(-0.5), delta: Float32(0.0001))
            // Scenario: cbrt()函数入参是Float32，返回值计算准确
        @Expect(cbrt(Float64(8.0)), Float64(2.0), delta: Float64(0.0001))
        //x为正整数，取得准确的立方根
        @Expect(cbrt(Float64(0.125)), Float64(0.5), delta: Float64(0.0001))
        //x为正小数，取得准确的立方根
        @Expect(cbrt(Float64(0)), Float64(0), delta: Float64(0.0001))
        //x=0:特殊值
        @Expect(cbrt(Float64(-0)), Float64(0), delta: Float64(0.0001))
        //x=-0：特殊值
        @Expect(cbrt(Float64(-8.0)), Float64(-2.0), delta: Float64(0.0001))
        //x为负整数，取得准确的立方根
        //x为负小数，取得准确的立方根
        @Expect(cbrt(Float64(-0.125)), Float64(-0.5), delta: Float64(0.0001))
            // Scenario: cbrt()函数入参是nan，返回值是nan
        //x为Float16:NaN，返回Float16:NaN
        @Expect(cbrt(nan16).isNaN(), true)
        @Expect(cbrt(-nan16).isNaN(), true)
        @Expect(cbrt(nan32).isNaN(), true)
        @Expect(cbrt(-nan32).isNaN(), true)
        @Expect(cbrt(nan64).isNaN(), true)
        @Expect(cbrt(-nan64).isNaN(), true)
            // Scenario: cbrt()函数入参是inf，返回值是inf
        @Expect(inf16.isInf(), true)
        @Expect((-inf16).isInf(), true)
        @Expect(inf32.isInf(), true)
        @Expect((-inf32).isInf(), true)
        @Expect(inf64.isInf(), true)
        @Expect((-inf64).isInf(), true)
    }
}
