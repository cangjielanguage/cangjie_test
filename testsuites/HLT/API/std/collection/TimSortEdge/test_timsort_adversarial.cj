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

var cmpCalls = 0

func revCmp(x: Int64, y: Int64): Ordering {
    cmpCalls += 1
    if (x > y) { return Ordering.LT }
    if (x < y) { return Ordering.GT }
    return Ordering.EQ
}

func fwdCmp(x: Int64, y: Int64): Ordering {
    cmpCalls += 1
    if (x < y) { return Ordering.LT }
    if (x > y) { return Ordering.GT }
    return Ordering.EQ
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

func isSortedDesc(a: ArrayList<Int64>): Bool {
    for (i in 0..a.size - 1) {
        if (a[i] < a[i + 1]) { return false }
    }
    return true
}

func isSortedAsc(a: ArrayList<Int64>): Bool {
    for (i in 0..a.size - 1) {
        if (a[i] > a[i + 1]) { return false }
    }
    return true
}

func alternating(n: Int64, hi: Int64): ArrayList<Int64> {
    let a = ArrayList<Int64>()
    for (i in 1..n + 1) {
        let v = if (i % 2 == 0) { i } else { hi - i }
        a.add(v)
    }
    return a
}

@Test
class TestTimsortAdversarial {
    @TestCase
    func asc33ReverseComparatorJdk8072909Shape(): Unit {
        let a = ArrayList<Int64>()
        for (i in 1..34) { a.add(i) }
        let want = a.clone()
        cmpCalls = 0
        a.sortBy(stable: true, comparator: revCmp)
        @Expect(isSortedDesc(a), true)
        @Expect(multisetOk(a, want), true)
        @Expect(cmpCalls > 0, true)
    }

    @TestCase
    func descending32TailSegmentShape(): Unit {
        let a = ArrayList<Int64>()
        for (i in 1..33) { a.add(34 - i) }
        for (i in 1..4) { a.add(35 + i) }
        let want = a.clone()
        a.sortBy(stable: true, comparator: fwdCmp)
        @Expect(isSortedAsc(a), true)
        @Expect(multisetOk(a, want), true)
    }

    @TestCase
    func alternatingRuns20Shape(): Unit {
        let a = alternating(20, 22)
        let want = a.clone()
        a.sortBy(stable: true, comparator: fwdCmp)
        @Expect(isSortedAsc(a), true)
        @Expect(multisetOk(a, want), true)
    }

    @TestCase
    func duplicateHeavy200Shape(): Unit {
        let a = ArrayList<Int64>()
        for (i in 1..201) { a.add(i % 5) }
        let want = a.clone()
        a.sortBy(stable: true, comparator: fwdCmp)
        @Expect(isSortedAsc(a), true)
        @Expect(multisetOk(a, want), true)
    }

    @TestCase
    func pairs40ReverseShape(): Unit {
        let a = alternating(40, 42)
        let want = a.clone()
        a.sortBy(stable: true, comparator: revCmp)
        @Expect(isSortedDesc(a), true)
        @Expect(multisetOk(a, want), true)
    }
}
