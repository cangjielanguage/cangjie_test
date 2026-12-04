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
public class Test_math_trunc_03_NaN {
    @TestCase
    func case01(): Unit {

            // Scenario: public func trunc(x: float16) : float16
        @Expect(trunc(nan16).isNaN(), true)
        @Expect(trunc(-nan16).isNaN(), true)
            // Scenario: public func trunc(x: float32) : float32
        @Expect(trunc(nan32).isNaN(), true)
        @Expect(trunc(-nan32).isNaN(), true)
            // Scenario: public func trunc(x: float64) : float64
        @Expect(trunc(nan64).isNaN(), true)
        @Expect(trunc(-nan64).isNaN(), true)
    }
}
