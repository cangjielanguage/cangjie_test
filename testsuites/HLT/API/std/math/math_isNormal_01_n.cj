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
public class Test_math_isNormal_01_n {
    @TestCase
    func case01(): Unit {

        var m1: Float16 = 3.876575
        var m2: Float32 = 3.876575
        var m3: Float64 = 3.876575
            // Scenario: 入参既不是0,无穷,也不是nan
        @Expect(m1.isNormal(), true)
        @Expect(m2.isNormal(), true)
        @Expect(m3.isNormal(), true)
            // Scenario: 入参是0，返回false
        @Expect(Float16(0).isNormal(), false)
        @Expect(Float16(-0).isNormal(), false)
        @Expect(Float32(0).isNormal(), false)
        @Expect(Float32(-0).isNormal(), false)
        @Expect(Float64(0).isNormal(), false)
        @Expect(Float64(-0).isNormal(), false)
            // Scenario: 入参是nan，返回false
        @Expect(nan16.isNormal(), false)
        @Expect((-nan16).isNormal(), false)
        @Expect(nan32.isNormal(), false)
        @Expect((-nan32).isNormal(), false)
        @Expect(nan64.isNormal(), false)
        @Expect((-nan64).isNormal(), false)
            // Scenario: 入参是inf，返回false
        @Expect(inf16.isNormal(), false)
        @Expect((-inf16).isNormal(), false)
        @Expect(inf32.isNormal(), false)
        @Expect((-inf32).isNormal(), false)
        @Expect(inf64.isNormal(), false)
        @Expect((-inf64).isNormal(), false)
    }
}
