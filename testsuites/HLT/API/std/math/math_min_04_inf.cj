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
public class Test_math_min_04_inf {
    @TestCase
    func case01(): Unit {

            // Scenario: public func min(a: Float16, b: Float16): Float16
        @Expect(min(inf16, Float16(5)), Float16(5), delta: Float16(0.0001))
        @Expect(min(Float16(5), inf16), Float16(5), delta: Float16(0.0001))
        @Expect(min(-inf16, Float16(5)), -inf16)
        @Expect(min(Float16(5), -inf16), -inf16)
        @Expect(min(inf16, inf16), inf16)
        @Expect(min(-inf16, inf16), -inf16)
            // Scenario: public func min(a: Float32, b: Float32): Float32
        @Expect(min(inf32, Float32(5)), Float32(5), delta: Float32(0.0001))
        @Expect(min(Float32(5), inf32), Float32(5), delta: Float32(0.0001))
        @Expect(min(-inf32, Float32(5)), -inf32)
        @Expect(min(Float32(5), -inf32), -inf32)
        @Expect(min(inf32, inf32), inf32)
        @Expect(min(-inf32, inf32), -inf32)
            // Scenario: public func min(a: Float64, b: Float64): Float64
        @Expect(min(inf64, Float64(5)), Float64(5), delta: Float64(0.0001))
        @Expect(min(Float64(5), inf64), Float64(5), delta: Float64(0.0001))
        @Expect(min(-inf64, Float64(5)), -inf64)
        @Expect(min(Float64(5), -inf64), -inf64)
        @Expect(min(inf64, inf64), inf64)
        @Expect(min(-inf64, inf64), -inf64)
    }
}
