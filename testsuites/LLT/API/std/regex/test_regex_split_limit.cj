/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */
// EXEC:  %compiler %cmp_opt %f -o %output %cmp_utest_opt
// EXEC: %run %run_opt %output %run_utest_opt

// Regression for Regex.split(input, limit): `limit` is the maximum number of
// substrings, not a capacity hint. A huge limit (e.g. Int64.Max) used to trigger
// an eager Array preallocation of `limit` slots and abort the process with an
// uncatchable "Out of memory".

import std.regex.*

@Test
public class RegexSplitLimitTest {
    @TestCase
    func hugeLimitEqualsUnlimitedSplit(): Unit {
        let r = Regex(",")
        let huge = r.split("a,b,c", Int64.Max)
        @Expect(huge.size, 3)
        @Expect(huge[0], "a")
        @Expect(huge[1], "b")
        @Expect(huge[2], "c")
    }

    @TestCase
    func largeButFeasibleLimitEqualsUnlimitedSplit(): Unit {
        let r = Regex(",")
        @Expect(r.split("a,b,c", 1_000_000).size, 3)
        let rx = Regex("x")
        let parts = rx.split("axbx", 1_000_000)
        @Expect(parts.size, 3)
        @Expect(parts[0], "a")
        @Expect(parts[1], "b")
        @Expect(parts[2], "")
    }

    @TestCase
    func limitIsMaxSegmentCount(): Unit {
        let r = Regex(",")
        @Expect(r.split("a,b,c,d", 1).size, 1)
        let two = r.split("a,b,c,d", 2)
        @Expect(two.size, 2)
        @Expect(two[0], "a")
        @Expect(two[1], "b,c,d")
        @Expect(r.split("a,b,c,d", 4).size, 4)
        @Expect(r.split("a,b,c,d", 5).size, 4)
        @Expect(r.split("a,b,c,d", 0).size, 4)
        @Expect(r.split("a,b,c,d", -1).size, 4)
    }

    @TestCase
    func zeroWidthPatternHugeLimit(): Unit {
        let rz = Regex("")
        let parts = rz.split("abc", Int64.Max)
        @Expect(parts.size, 5)
        @Expect(parts[0], "")
        @Expect(parts[1], "a")
        @Expect(parts[4], "")
    }

    @TestCase
    func matcherSplitSharesLimitSemantics(): Unit {
        let r = Regex(",")
        let parts = r.matcher("a,b,c,d").split(2)
        @Expect(parts.size, 2)
        @Expect(parts[0], "a")
        @Expect(parts[1], "b,c,d")
    }
}
