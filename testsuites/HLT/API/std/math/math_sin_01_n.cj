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
public class Test_math_sin_01_n {
    @TestCase
    func case01(): Unit {

            // Scenario: public func sin(x: Float16): Float16
        @Expect(sin(Float16(-1.57)), Float16(-1), delta: Float16(0.001))
        @Expect(sin(Float16(1.57)), Float16(1), delta: Float16(0.001))
            // Scenario: public func sin(x: Float32): Float32
        @Expect(sin(Float32(-1.57)), Float32(-1), delta: Float32(0.001))
        @Expect(sin(Float32(1.57)), Float32(1), delta: Float32(0.001))
            // Scenario: public func sin(x: Float64): Float64
        @Expect(sin(Float64(-1.57)), Float64(-1), delta: Float64(0.001))
        @Expect(sin(Float64(1.57)), Float64(1), delta: Float64(0.001))
    }
}
