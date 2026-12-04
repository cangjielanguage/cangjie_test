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
public class Test_math_max_05_nan {
    @TestCase
    func case01(): Unit {

            // Scenario: public func max(a: Float16, b: Float16): Float16
        @Expect(Float16.max(Float16(5), nan16).isNaN(), true)
        @Expect(Float16.max(nan16, nan16).isNaN(), true)
        @Expect(Float16.max(nan16, Float16(5)).isNaN(), true)
            // Scenario: public func max(a: Float32, b: Float32): Float32
        @Expect(Float32.max(Float32(5), nan32).isNaN(), true)
        @Expect(Float32.max(nan32, nan32).isNaN(), true)
        @Expect(Float32.max(nan32, Float32(5)).isNaN(), true)
            // Scenario: public func max(a: Float64, b: Float64): Float64
        @Expect(Float64.max(Float64(5), nan64).isNaN(), true)
        @Expect(Float64.max(nan64, nan64).isNaN(), true)
        @Expect(Float64.max(nan64, Float64(5)).isNaN(), true)
    }
}
