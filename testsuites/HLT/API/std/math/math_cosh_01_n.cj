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
public class Test_math_cosh_01_n {
    @TestCase
    func case01(): Unit {

            // Scenario: public func cosh(x: Float16): Float16
        @Expect(cosh(Float16(-1)), Float16(1.542969), delta: Float16(0.0001))
        @Expect(cosh(Float16(1)), Float16(1.542969), delta: Float16(0.0001))
        @Expect(cosh(Float16(0)), Float16(1), delta: Float16(0.0001))
        @Expect(cosh(inf16), inf16)
        @Expect(cosh(-inf16), inf16)
            // Scenario: public func cosh(x: Float32): Float32
        @Expect(cosh(Float32(-1)), Float32(1.543081), delta: Float32(0.0001))
        @Expect(cosh(Float32(1)), Float32(1.543081), delta: Float32(0.0001))
        @Expect(cosh(Float32(0)), Float32(1), delta: Float32(0.0001))
        @Expect(cosh(inf32), inf32)
        @Expect(cosh(-inf32), inf32)
            // Scenario: public func cosh(x: Float64): Float64
        @Expect(cosh(Float64(-1)), Float64(1.543081), delta: Float64(0.0001))
        @Expect(cosh(Float64(1)), Float64(1.543081), delta: Float64(0.0001))
        @Expect(cosh(Float64(0)), Float64(1), delta: Float64(0.0001))
        @Expect(cosh(inf64), inf64)
        @Expect(cosh(-inf64), inf64)
            // Scenario: 入参是nan
        @Expect(cosh(nan16).isNaN(), true)
        @Expect(cosh(-nan16).isNaN(), true)
        @Expect(cosh(nan32).isNaN(), true)
        @Expect(cosh(-nan32).isNaN(), true)
        @Expect(cosh(nan64).isNaN(), true)
        @Expect(cosh(-nan64).isNaN(), true)
    }
}
