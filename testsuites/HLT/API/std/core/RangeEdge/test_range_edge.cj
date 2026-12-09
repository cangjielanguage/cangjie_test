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

@Test
class TestRangeEdge {
    @TestCase
    func rangeProps(): Unit {
        let r = 1..5
        @Expect(r.start, 1)
        @Expect(r.end, 5)
        @Expect(r.step, 1)
        @Expect(r.isClosed, false)
        @Expect(r.hasStart, true)
        @Expect(r.hasEnd, true)
    }

    @TestCase
    func rangeIterationCounts(): Unit {
        var n = 0
        for (x in 1..5) { n += 1 }
        @Expect(n, 4)
        var m = 0
        for (x in 1..=5) { m += 1 }
        @Expect(m, 5)
        @Expect((1..=5).isClosed, true)
    }

    @TestCase
    func emptyAndReversedRanges(): Unit {
        var n = 0
        for (x in 5..1) { n += 1 }
        @Expect(n, 0)
        for (x in 1..1) { n += 1 }
        @Expect(n, 0)
    }

    @TestCase
    func rangeEquality(): Unit {
        @Expect(1..5 == 1..5, true)
        @Expect(1..5 == 1..=5, false)
        @Expect(1..5 != 2..5, true)
    }

    @TestCase
    func rangeWithStep(): Unit {
        var n = 0
        for (x in 0..10 : 3) { n += 1 }
        @Expect(n, 4)
    }
}
