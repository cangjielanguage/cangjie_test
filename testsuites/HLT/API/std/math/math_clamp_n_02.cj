/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 * 
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 1

// EXEC: %compiler %cmp_opt %f %cmp_utest_opt -o %output
// RUN-EXEC: %run %run_opt %output %run_utest_opt %run_args
import std.math.*
import std.unittest.*
import std.unittest.testmacro.*
@Test
public class Test_math_clamp_n_02 {
    @TestCase
    func case01(): Unit {

            // Scenario: clamp（）函数入参是Float16，且min=max=v
        @Expect(clamp(Float16(5.83), Float16(5.83), Float16(5.83)), Float16(5.83), delta: Float16(0.0001))
        @Expect(clamp(Float16(-5.83), Float16(-5.83), Float16(-5.83)), Float16(-5.83), delta: Float16(0.0001))
            // Scenario: clamp（）函数入参是Float32，且min=max=v
        @Expect(clamp(Float32(5.83), Float32(5.83), Float32(5.83)), Float32(5.83), delta: Float32(0.0001))
        @Expect(clamp(Float32(-5.83), Float32(-5.83), Float32(-5.83)), Float32(-5.83), delta: Float32(0.0001))
            // Scenario: clamp（）函数入参是Float64，且min=max=v
        @Expect(clamp(Float64(5.83), Float64(5.83), Float64(5.83)), Float64(5.83), delta: Float64(0.0001))
        @Expect(clamp(Float64(-5.83), Float64(-5.83), Float64(-5.83)), Float64(-5.83), delta: Float64(0.0001))
    }
}
