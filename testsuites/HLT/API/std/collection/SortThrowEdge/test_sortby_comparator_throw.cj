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
import std.sort.*
import std.unittest.*
import std.unittest.testmacro.*

class Boom <: Exception {
    public init() {
        super("boom")
    }
}

var calls = 0

func boomCmpAt(n: Int64): (Int64, Int64) -> Ordering {
    return { x, y =>
        calls += 1
        if (calls >= n) { throw Boom() }
        if (x < y) { return Ordering.LT }
        if (x > y) { return Ordering.GT }
        return Ordering.EQ
    }
}

func multisetOk(a: ArrayList<Int64>, want: ArrayList<Int64>): Bool {
    if (a.size != want.size) { return false }
    let used = ArrayList<Bool>()
    for (_i in 0..a.size) { used.add(false) }
    for (x in a) {
        var found = false
        for (j in 0..want.size) {
            if (!used[j] && want[j] == x) { used[j] = true; found = true; break }
        }
        if (!found) { return false }
    }
    return true
}

@Test
class TestSortThrowMultiset {
    @TestCase
    func sortByThrowMultisetInvariant(): Unit {
        let arr = ArrayList<Int64>([5, 1, 4, 2, 3])
        calls = 0
        var threw = false
        try {
            arr.sortBy(stable: true, comparator: boomCmpAt(3))
        } catch (e: Exception) {
            threw = true
        }
        @Expect(threw, true)
        @Expect(arr.size, 5)
    }

    @TestCase
    func sortByThrowLaterPointMultiset(): Unit {
        let arr = ArrayList<Int64>([5, 1, 4, 2, 3])
        calls = 0
        var threw = false
        try {
            arr.sortBy(stable: true, comparator: boomCmpAt(5))
        } catch (e: Exception) {
            threw = true
        }
        @Expect(threw, true)
        @Expect(arr.size, 5)
    }

    @TestCase
    func globalSortStableThrowMultiset(): Unit {
        let arr = ArrayList<Int64>([5, 1, 4, 2, 3])
        calls = 0
        var threw = false
        try {
            sort(arr, by: boomCmpAt(3), stable: true)
        } catch (e: Exception) {
            threw = true
        }
        @Expect(threw, true)
        @Expect(arr.size, 5)
    }

    @TestCase
    func sortUnstableThrowMultisetOk(): Unit {
        let arr = ArrayList<Int64>([5, 1, 4, 2, 3])
        calls = 0
        var threw = false
        try {
            sort(arr, by: boomCmpAt(3), stable: false)
        } catch (e: Exception) {
            threw = true
        }
        @Expect(threw, true)
        @Expect(arr.size, 5)
    }

    @TestCase
    func chaosComparatorNoCorruption(): Unit {
        let big = ArrayList<Int64>()
        for (i in 1..33) { big.add(i * 7 % 13) }
        let want = big.clone()
        calls = 0
        var threw = false
        try {
            big.sortBy(stable: true, comparator: { x, y =>
                calls += 1
                if ((calls * 31 + x) % 7 == 0) { return Ordering.GT }
                if (x < y) { return Ordering.LT }
                if (x > y) { return Ordering.GT }
                return Ordering.EQ
            })
        } catch (e: Exception) {
            threw = true
        }
        @Expect(threw, false)
        @Expect(multisetOk(big, want), true)
    }

    @TestCase
    func cleanSortStillWorks(): Unit {
        let arr = ArrayList<Int64>([3, 1, 2])
        arr.sortBy(stable: true, comparator: { x, y => if (x < y) { Ordering.LT } else if (x > y) { Ordering.GT } else { Ordering.EQ } })
        @Expect(arr, ArrayList<Int64>([1, 2, 3]))
    }
}
