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
public class Test_math_atan_n_01 {
    @TestCase
    func case01(): Unit {

            // Scenario: atan()入参是Float16,且在定义域范围内，返回正常值
        @Expect(atan(Float16(-1)), Float16(-0.785156), delta: Float16(0.0001))
        //x为负数
        @Expect(atan(Float16(1)), Float16(0.785156), delta: Float16(0.0001))
        //x为正数
        @Expect(atan(Float16(inf16)), Float16(1.5707), delta: Float16(0.0001))
        //x为inf
        //x为-inf
        @Expect(atan(Float16(-inf16)), Float16(-1.5707), delta: Float16(0.0001))
            // Scenario: atan()入参是Float32,且在定义域范围内，返回正常值
        @Expect(atan(Float32(-1)), Float32(-0.785398), delta: Float32(0.0001))
        //x为负数
        @Expect(atan(Float32(1)), Float32(0.785398), delta: Float32(0.0001))
        //x为正数
        @Expect(atan(Float32(inf32)), Float32(1.5707), delta: Float32(0.0001))
        //x为inf
        //x为-inf
        @Expect(atan(Float32(-inf32)), Float32(-1.5707), delta: Float32(0.0001))
            // Scenario: atan()入参是Float64,且在定义域范围内，返回正常值
        @Expect(atan(Float64(-1)), Float64(-0.785398), delta: Float64(0.0001))
        //x为负数
        @Expect(atan(Float64(1)), Float64(0.785398), delta: Float64(0.0001))
        //x为正数
        @Expect(atan(Float64(inf64)), Float64(1.5707), delta: Float64(0.0001))
        //x为inf
        //x为-inf
        @Expect(atan(Float64(-inf64)), Float64(-1.5707), delta: Float64(0.0001))
            // Scenario: atan()入参是nan,返回nan
        @Expect(atan(nan16).isNaN(), true)
        @Expect(atan(-nan16).isNaN(), true)
        @Expect(atan(nan32).isNaN(), true)
        @Expect(atan(-nan32).isNaN(), true)
        @Expect(atan(nan64).isNaN(), true)
        @Expect(atan(-nan64).isNaN(), true)
    }
}
