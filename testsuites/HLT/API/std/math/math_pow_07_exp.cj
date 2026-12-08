/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 * 
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 2

// EXEC: %compiler %cmp_opt %f %cmp_utest_opt -o %output
// RUN-EXEC: %run %run_opt %output %run_utest_opt %run_args

import std.math.*
import std.unittest.*
import std.unittest.testmacro.*
@Test
public class Test_math_pow_07_exp {
    @TestCase
    func case01(): Unit {

            // Scenario: public func pow(base: float64, exponent: float64) : float64
        @Expect(pow(Float64(-2.2), Float64(2.2)).isNaN(), true)
        @Expect(pow(Float64(-2.2), Float64(-2.2)).isNaN(), true)
        @Expect(pow(Float64(-2), Float64(2.2)).isNaN(), true)
        @Expect(pow(Float64(-2), Float64(-2.2)).isNaN(), true)
            // Scenario: public func pow(base: float32, exponent: float32) : float32
        @Expect(pow(Float32(-2.2), Float32(2.2)).isNaN(), true)
        @Expect(pow(Float32(-2.2), Float32(-2.2)).isNaN(), true)
        @Expect(pow(Float32(-2), Float32(2.2)).isNaN(), true)
        @Expect(pow(Float32(-2), Float32(-2.2)).isNaN(), true)
    }
}
