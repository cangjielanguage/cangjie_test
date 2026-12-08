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
public class Test_math_pow_05_nan {
    @TestCase
    func case01(): Unit {

            // Scenario: public func pow(base: float32, exponent: float32) : float32
        @Expect(pow(Float32(2.2), nan32).isNaN(), true)
        @Expect(pow(Float32(2.2), -nan32).isNaN(), true)
        @Expect(pow(nan32, Float32(2.2)).isNaN(), true)
        @Expect(pow(-nan32, Float32(2.2)).isNaN(), true)
        @Expect(pow(nan32, nan32).isNaN(), true)
        @Expect(pow(nan32, -nan32).isNaN(), true)
        @Expect(pow(-nan32, nan32).isNaN(), true)
        @Expect(pow(-nan32, -nan32).isNaN(), true)
            // Scenario: public func pow(base: float64, exponent: float64) : float64
        @Expect(pow(Float64(2.2), nan64).isNaN(), true)
        @Expect(pow(Float64(2.2), (-nan64)).isNaN(), true)
        @Expect(pow(nan64, Float64(2.2)).isNaN(), true)
        @Expect(pow(-nan64, Float64(2.2)).isNaN(), true)
        @Expect(pow(nan64, nan64).isNaN(), true)
        @Expect(pow(nan64, -nan64).isNaN(), true)
        @Expect(pow(-nan64, nan64).isNaN(), true)
        @Expect(pow(-nan64, -nan64).isNaN(), true)
    }
}
