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

import std.collection.*
import std.unittest.*
import std.unittest.testmacro.*

func chaosCmp(a: Int64, b: Int64): Ordering {
    if ((a * 7 + b * 13) % 3 == 0) { return Ordering.EQ }
    if ((a + b) % 2 == 0) { return Ordering.LT }
    return Ordering.GT
}

@Test
class TestChaosThresholdLower {
    @TestCase
    func chaosComparatorN80NoInternalOobe(): Unit {
        let a = ArrayList<Int64>()
        for (i in 0..80) { a.add(i) }
        var internalOobe = false
        try {
            a.sortBy(stable: true, comparator: chaosCmp)
        } catch (e: IndexOutOfBoundsException) {
            internalOobe = true
        } catch (e: Exception) {
        }
        @Expect(internalOobe, false)
    }

    @TestCase
    func chaosComparatorN64Healthy(): Unit {
        let a = ArrayList<Int64>()
        for (i in 0..64) { a.add(i) }
        var internalOobe = false
        try {
            a.sortBy(stable: true, comparator: chaosCmp)
        } catch (e: IndexOutOfBoundsException) {
            internalOobe = true
        } catch (e: Exception) {
        }
        @Expect(internalOobe, false)
    }

    @TestCase
    func chaosComparatorN80UnstableHealthy(): Unit {
        let a = ArrayList<Int64>()
        for (i in 0..80) { a.add(i) }
        var internalOobe = false
        try {
            a.sortBy(stable: false, comparator: chaosCmp)
        } catch (e: IndexOutOfBoundsException) {
            internalOobe = true
        } catch (e: Exception) {
        }
        @Expect(internalOobe, false)
    }

    @TestCase
    func chaosComparatorN80ContentConservedAfterThrow(): Unit {
        let a = ArrayList<Int64>()
        for (i in 0..80) { a.add(i) }
        try {
            a.sortBy(stable: true, comparator: chaosCmp)
        } catch (e: Exception) {
        }
        let seen = HashSet<Int64>()
        var conserved = a.size == 80
        for (x in a) {
            if (x < 0 || x >= 80) { conserved = false }
            seen.add(x)
        }
        if (seen.size != 80) { conserved = false }
        @Expect(conserved, true)
    }
}
