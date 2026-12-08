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
public class Test_math_erf_01_n {
    @TestCase
    func case01(): Unit {

            // Scenario: public func erf(x: float16) : float16
        @Expect(erf(Float16(-0.52452)), Float16(-0.541992), delta: Float16(0.001))
        @Expect(erf(Float16(0.52452)), Float16(0.541992), delta: Float16(0.001))
        @Expect(erf(Float16(0)), Float16(0), delta: Float16(0.001))
        @Expect(erf(Float16(inf16)), Float16(1), delta: Float16(0.001))
        @Expect(erf(Float16(-inf16)), Float16(-1), delta: Float16(0.001))
            // Scenario: public func erf(x: float32) : float32
        @Expect(erf(Float32(-0.52452)), Float32(-0.541781), delta: Float32(0.0001))
        @Expect(erf(Float32(0.52452)), Float32(0.541781), delta: Float32(0.0001))
        @Expect(erf(Float32(0)), Float32(0), delta: Float32(0.0001))
        @Expect(erf(Float32(inf32)), Float32(1), delta: Float32(0.001))
        @Expect(erf(Float32(-inf32)), Float32(-1), delta: Float32(0.001))
            // Scenario: public func erf(x: float64) : float64
        @Expect(erf(Float64(-0.52452)), Float64(-0.541781), delta: Float64(0.0001))
        @Expect(erf(Float64(0.52452)), Float64(0.541781), delta: Float64(0.0001))
        @Expect(erf(Float64(0)), Float64(0), delta: Float64(0.0001))
        @Expect(erf(Float64(inf64)), Float64(1), delta: Float64(0.001))
        @Expect(erf(Float64(-inf64)), Float64(-1), delta: Float64(0.001))
            // Scenario: 入参是nan
        @Expect(erf(nan16).isNaN(), true)
        @Expect(erf(-nan16).isNaN(), true)
        @Expect(erf(nan32).isNaN(), true)
        @Expect(erf(-nan32).isNaN(), true)
        @Expect(erf(nan64).isNaN(), true)
        @Expect(erf(-nan64).isNaN(), true)
    }
}
