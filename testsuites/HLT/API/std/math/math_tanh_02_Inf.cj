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
public class Test_math_tanh_02_Inf {
    @TestCase
    func case01(): Unit {

            // Scenario: public func tanh(x: Float16): Float16入参是inf
        @Expect(tanh(inf16), Float16(1.0), delta: Float16(0.0001))
        @Expect(tanh(-inf16), Float16(-1), delta: Float16(0.0001))
            // Scenario: public func tanh(x: Float32): Float32入参是inf
        @Expect(tanh(inf32), Float32(1.0), delta: Float32(0.0001))
        @Expect(tanh(-inf32), Float32(-1), delta: Float32(0.0001))
            // Scenario: public func tanh(x: Float64): Float64入参是inf
        @Expect(tanh(inf64), Float64(1.0), delta: Float64(0.0001))
        @Expect(tanh(-inf64), Float64(-1), delta: Float64(0.0001))
    }
}
