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
public class Test_math_acosh_n_01 {
    @TestCase
    func case01(): Unit {

            // Scenario: acosh()函数入参是Float16,且在定义域范围之内，返回值是其函数值
        @Expect(acosh(Float16(1)), Float16(0.000000), delta: Float16(0.001))
        @Expect(acosh(Float16(1.1)), Float16(0.443604), delta: Float16(0.001))
            // Scenario: acosh()函数入参是Float32,且在定义域范围之内，返回值是其函数值
        @Expect(acosh(Float32(1)), Float32(0.000000), delta: Float32(0.0001))
        @Expect(acosh(Float32(1.1)), Float32(0.443568), delta: Float32(0.0001))
            // Scenario: acosh()函数入参是Float64,且在定义域范围之内，返回值是其函数值
        @Expect(acosh(Float64(1)), Float64(0.000000), delta: Float64(0.0001))
        @Expect(acosh(Float64(1.1)), Float64(0.443568), delta: Float64(0.0001))
            // Scenario: acosh()函数入参是nan,返回值是nan
        @Expect(acosh(nan16).isNaN(), true)
        @Expect(acosh(-nan16).isNaN(), true)
        @Expect(acosh(nan32).isNaN(), true)
        @Expect(acosh(-nan32).isNaN(), true)
        @Expect(acosh(nan64).isNaN(), true)
        @Expect(acosh(-nan64).isNaN(), true)
            // Scenario: acosh()函数入参是inf,返回值是inf
        @Expect(acosh(inf16).isInf(), true)
        @Expect(acosh(inf32).isInf(), true)
        @Expect(acosh(inf64).isInf(), true)
    }
}
