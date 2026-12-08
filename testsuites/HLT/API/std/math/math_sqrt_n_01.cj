/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 * 
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0

// EXEC: %compiler %cmp_opt %f %cmp_utest_opt -o %output
// RUN-EXEC: %run %run_opt %output %run_utest_opt %run_args
import std.math.*
import std.unittest.*
import std.unittest.testmacro.*
@Test
public class Test_math_sqrt_n_01 {
    @TestCase
    func case01(): Unit {

            // Scenario: public func sqrt(a: float16): float16
        @Expect(sqrt(Float16(4.0)), Float16(2.0), delta: Float16(0.0001))
        @Expect(sqrt(Float16(0.25)), Float16(0.5), delta: Float16(0.0001))
        @Expect(sqrt(Float16(0)), Float16(0), delta: Float16(0.0001))
        @Expect(sqrt(Float16(-0)), Float16(0), delta: Float16(0.0001))
            // Scenario: public func sqrt(a: float32): float32
        @Expect(sqrt(Float32(4.0)), Float32(2.0), delta: Float32(0.0001))
        @Expect(sqrt(Float32(0.25)), Float32(0.5), delta: Float32(0.0001))
        @Expect(sqrt(Float32(0)), Float32(0), delta: Float32(0.0001))
        @Expect(sqrt(Float32(-0)), Float32(0), delta: Float32(0.0001))
            // Scenario: public func sqrt(a: float64): float64
        @Expect(sqrt(Float64(4.0)), Float64(2.0), delta: Float64(0.0001))
        @Expect(sqrt(Float64(0.25)), Float64(0.5), delta: Float64(0.0001))
        @Expect(sqrt(Float64(0)), Float64(0), delta: Float64(0.0001))
        @Expect(sqrt(Float64(-0)), Float64(0), delta: Float64(0.0001))
    }
}
