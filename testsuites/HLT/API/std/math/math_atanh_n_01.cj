/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 * 
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// DEPENDENCE: common.cj
// EXEC: %compiler %cmp_opt -o %output %f common.cj %cmp_utest_opt
// RUN-EXEC: %run %run_opt %output %run_utest_opt %run_args
import std.math.*
import std.unittest.*
import std.unittest.testmacro.*
@Test
public class Test_math_atanh_n_01 {
    @TestCase
    func case01(): Unit {

            // Scenario: atanh()入参是Float16,且在定义域范围内，返回正常值
        @Expect(atanh(Float16(-0.5)), Float16(-0.549316), delta: Float16(0.0001))
        //x为负数
        //x为正数
        @Expect(atanh(Float16(0.5)), Float16(0.549316), delta: Float16(0.0001))
            // Scenario: atanh()入参是Float32,且在定义域范围内，返回正常值
        @Expect(atanh(Float32(-0.5)), Float32(-0.549306), delta: Float32(0.0001))
        //x是负数
        //x为正数
        @Expect(atanh(Float32(0.5)), Float32(0.549306), delta: Float32(0.0001))
            // Scenario: atanh()入参是Float64,且在定义域范围内，返回正常值
        @Expect(atanh(Float64(-0.5)), Float64(-0.549306), delta: Float64(0.0001))
        //x为负数
        //x为正数
        @Expect(atanh(Float64(0.5)), Float64(0.549306), delta: Float64(0.0001))
            // Scenario: atanh()入参是nan，返回nan
        @Expect(atanh(nan16).isNaN(), true)
        @Expect(atanh(-nan16).isNaN(), true)
        @Expect(atanh(nan32).isNaN(), true)
        @Expect(atanh(-nan32).isNaN(), true)
        @Expect(atanh(nan64).isNaN(), true)
        @Expect(atanh(-nan64).isNaN(), true)
    }
}
