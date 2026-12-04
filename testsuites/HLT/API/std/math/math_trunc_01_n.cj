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
public class Test_math_trunc_01_n {
    @TestCase
    func case01(): Unit {

            // Scenario: public func trunc(x: float16) : float16
        @Expect(trunc(Float16(-4.9665)), Float16(-4), delta: Float16(0.000))
        @Expect(trunc(Float16(-10.25)), Float16(-10), delta: Float16(0.000))
        @Expect(trunc(Float16(10.25)), Float16(10), delta: Float16(0.000))
        @Expect(trunc(Float16(4.9665)), Float16(4), delta: Float16(0.000))
        @Expect(trunc(Float16(10)), Float16(10), delta: Float16(0.000))
        @Expect(trunc(Float16(-4)), Float16(-4), delta: Float16(0.000))
        @Expect(trunc(Float16(-0)), Float16(0), delta: Float16(0.000))
        @Expect(trunc(Float16(0)), Float16(0), delta: Float16(0.000))
            // Scenario: public func trunc(x: float32) : float32
        @Expect(trunc(Float32(-4.9665)), Float32(-4), delta: Float32(0.000))
        @Expect(trunc(Float32(-10.25)), Float32(-10), delta: Float32(0.000))
        @Expect(trunc(Float32(10.25)), Float32(10), delta: Float32(0.000))
        @Expect(trunc(Float32(4.9665)), Float32(4), delta: Float32(0.000))
        @Expect(trunc(Float32(10)), Float32(10), delta: Float32(0.000))
        @Expect(trunc(Float32(-4)), Float32(-4), delta: Float32(0.000))
        @Expect(trunc(Float32(-0)), Float32(0), delta: Float32(0.000))
        @Expect(trunc(Float32(0)), Float32(0), delta: Float32(0.000))
            // Scenario: public func trunc(x: float64) : float64
        @Expect(trunc(Float64(-4.9665)), Float64(-4), delta: Float64(0.000))
        @Expect(trunc(Float64(-10.25)), Float64(-10), delta: Float64(0.000))
        @Expect(trunc(Float64(10.25)), Float64(10), delta: Float64(0.000))
        @Expect(trunc(Float64(4.9665)), Float64(4), delta: Float64(0.000))
        @Expect(trunc(Float64(5)), Float64(5), delta: Float64(0.000))
        @Expect(trunc(Float64(-5)), Float64(-5), delta: Float64(0.000))
        @Expect(trunc(Float64(-0)), Float64(0), delta: Float64(0.000))
        @Expect(trunc(Float64(0)), Float64(0), delta: Float64(0.000))
    }
}
