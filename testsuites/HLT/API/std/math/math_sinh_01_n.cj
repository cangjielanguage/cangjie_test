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
public class Test_math_sinh_01_n {
    @TestCase
    func case01(): Unit {

            // Scenario: public func sinh(x: Float16): Float16
        @Expect(sinh(Float16(-1)), Float16(-1.174805), delta: Float16(0.0001))
        @Expect(sinh(Float16(1)), Float16(1.174805), delta: Float16(0.0001))
            // Scenario: public func sinh(x: Float32): Float32
        @Expect(sinh(Float32(-1)), Float32(-1.175201), delta: Float32(0.0001))
        @Expect(sinh(Float32(1)), Float32(1.175201), delta: Float32(0.0001))
            // Scenario: public func sinh(x: Float64): Float64
        @Expect(sinh(Float64(-1)), Float64(-1.175201), delta: Float64(0.0001))
        @Expect(sinh(Float64(1)), Float64(1.175201), delta: Float64(0.0001))
    }
}
