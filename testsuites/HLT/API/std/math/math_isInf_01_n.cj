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
public class Test_math_isInf_01_n {
    @TestCase
    func case01(): Unit {

            // Scenario: 入参是inf
        @Expect(inf16.isInf(), true)
        @Expect((-inf16).isInf(), true)
        @Expect(inf32.isInf(), true)
        @Expect((-inf32).isInf(), true)
        @Expect(inf64.isInf(), true)
        @Expect((-inf64).isInf(), true)
            // Scenario: 入参不是是inf
        @Expect(Float16(0.0).isInf(), false)
        @Expect(Float16(-0.0).isInf(), false)
        @Expect(Float32(0.0).isInf(), false)
        @Expect(Float32(-0.0).isInf(), false)
        @Expect(Float64(0.0).isInf(), false)
        @Expect(Float64(-0.0).isInf(), false)
    }
}
