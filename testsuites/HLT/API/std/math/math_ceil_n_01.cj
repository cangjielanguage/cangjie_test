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
public class Test_math_ceil_n_01 {
    @TestCase
    func case01(): Unit {

            // Scenario: ceil()函数入参是Float16，返回值结果正确
        @Expect(ceil(Float16(-4.9665)), Float16(-4), delta: Float16(0.0001))
        @Expect(ceil(Float16(-10.25)), Float16(-10), delta: Float16(0.0001))
        @Expect(ceil(Float16(10.25)), Float16(11), delta: Float16(0.0001))
        @Expect(ceil(Float16(4.9665)), Float16(5), delta: Float16(0.0001))
        @Expect(ceil(Float16(10)), Float16(10), delta: Float16(0.0001))
        @Expect(ceil(Float16(-5)), Float16(-5), delta: Float16(0.0001))
        @Expect(ceil(Float16(-0)), Float16(0), delta: Float16(0.0001))
        @Expect(ceil(Float16(0)), Float16(0), delta: Float16(0.0001))
            // Scenario: ceil()函数入参是Float32，返回值结果正确
        @Expect(ceil(Float32(-4.9665)), Float32(-4), delta: Float32(0.0001))
        @Expect(ceil(Float32(-10.25)), Float32(-10), delta: Float32(0.0001))
        @Expect(ceil(Float32(10.25)), Float32(11), delta: Float32(0.0001))
        @Expect(ceil(Float32(4.9665)), Float32(5), delta: Float32(0.0001))
        @Expect(ceil(Float32(10)), Float32(10), delta: Float32(0.0001))
        @Expect(ceil(Float32(-5)), Float32(-5), delta: Float32(0.0001))
        @Expect(ceil(Float32(-0)), Float32(0), delta: Float32(0.0001))
        @Expect(ceil(Float32(0)), Float32(0), delta: Float32(0.0001))
            // Scenario: ceil()函数入参是Float64，返回值结果正确
        @Expect(ceil(Float64(-4.9665)), Float64(-4), delta: Float64(0.0001))
        //x为负数，靠近下整
        @Expect(ceil(Float64(-10.25)), Float64(-10), delta: Float64(0.0001))
        //x为负数，靠近上整
        @Expect(ceil(Float64(10.25)), Float64(11), delta: Float64(0.0001))
        //x为正数，靠近上整
        @Expect(ceil(Float64(4.9665)), Float64(5), delta: Float64(0.0001))
        //x为正数，靠近下整
        @Expect(ceil(Float64(10)), Float64(10), delta: Float64(0.0001))
        //x为正整数
        @Expect(ceil(Float64(-5)), Float64(-5), delta: Float64(0.0001))
        //x为负整数
        @Expect(ceil(Float64(-0)), Float64(0), delta: Float64(0.0001))
        //特殊值0，预期结果正确
        @Expect(ceil(Float64(0)), Float64(0), delta: Float64(0.0001))
            // Scenario: ceil()函数入参是nan,返回值是nan
        @Expect(ceil(Float16(nan16)).isNaN(), true)
        @Expect(ceil(Float16(-nan16)).isNaN(), true)
        @Expect(ceil(Float16(nan32)).isNaN(), true)
        @Expect(ceil(Float16(-nan32)).isNaN(), true)
        @Expect(ceil(Float32(nan64)).isNaN(), true)
        @Expect(ceil(Float64(-nan64)).isNaN(), true)
            // Scenario: ceil()函数入参是inf,返回值是inf
        @Expect(ceil(inf16).isInf(), true)
        @Expect(ceil(-inf16).isInf(), true)
        @Expect(ceil(inf32).isInf(), true)
        @Expect(ceil(-inf32).isInf(), true)
        @Expect(ceil(inf64).isInf(), true)
        @Expect(ceil(-inf64).isInf(), true)
    }
}
