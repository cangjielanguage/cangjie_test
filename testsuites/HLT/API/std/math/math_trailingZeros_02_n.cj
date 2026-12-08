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
public class Test_math_trailingZeros_02_n {
    @TestCase
    func case01(): Unit {

        var m: Int64 = 0b111111111111111111111111111111111111111111111111111111111111101
            // Scenario: 不连续0，不在首位
        @Expect(leadingZeros(m), 1)
        var n: Int64 = 0b111111111111111111111111111111111111111111111111111111111111111
            // Scenario: 全1
        @Expect(trailingZeros(n), 0)
    }
}
