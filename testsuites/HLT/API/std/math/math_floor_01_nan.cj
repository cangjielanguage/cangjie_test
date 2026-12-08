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
public class Test_math_floor_01_nan {
    @TestCase
    func case01(): Unit {

            // Scenario: 入参是nan
        @Expect(floor(nan16).isNaN(), true)
        @Expect(floor(-nan16).isNaN(), true)
        @Expect(floor(nan32).isNaN(), true)
        @Expect(floor(-nan32).isNaN(), true)
        @Expect(floor(nan64).isNaN(), true)
        @Expect(floor(-nan64).isNaN(), true)
    }
}
