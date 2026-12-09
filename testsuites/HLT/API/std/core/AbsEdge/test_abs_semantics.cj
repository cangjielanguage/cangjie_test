/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 * 
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 1
// EXEC: %compiler %cmp_opt %f -o %output %cmp_utest_opt
// RUN-EXEC: %run %run_opt %output %run_utest_opt %run_args 

import std.unittest.*
import std.unittest.testmacro.*
import std.math.*

@Test
class TestAbsSemantics {
    @TestCase
    func absInt64MinThrows(): Unit {
        @AssertThrows[OverflowException]({ let _ = abs(Int64.Min) })
        @Expect(abs(Int64.Max), Int64.Max)
        @Expect(abs(-5), 5)
        @Expect(abs(0), 0)
    }

    @TestCase
    func absFloatSpecials(): Unit {
        @Expect(abs(-0.0).toString(), "0.000000")
        @Expect(abs(0.0 / 0.0).toString(), "nan")
        @Expect(abs(-1.5), 1.5)
        @Expect(abs(-1.0e308), 1.0e308)
    }
}
