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

func mkts(lo: Int64, hi: Int64): TreeSet<Int64> {
    let s = TreeSet<Int64>()
    for (i in lo..hi + 1) { s.add(i) }
    return s
}

func mkhs(lo: Int64, hi: Int64): HashSet<Int64> {
    let s = HashSet<Int64>()
    for (i in lo..hi + 1) { s.add(i) }
    return s
}

func drainFirst(s: TreeSet<Int64>): ArrayList<Int64> {
    let out = ArrayList<Int64>()
    while (s.size > 0) {
        out.add(s.removeFirst().getOrThrow())
    }
    return out
}

func drainLast(s: TreeSet<Int64>): ArrayList<Int64> {
    let out = ArrayList<Int64>()
    while (s.size > 0) {
        out.add(s.removeLast().getOrThrow())
    }
    return out
}

@Test
class TestCollectionSortedSetNav {
    @TestCase
    func removeFirstDrainAscending(): Unit {
        let ts = mkts(1, 5)
        @Expect(drainFirst(ts), ArrayList<Int64>([1, 2, 3, 4, 5]))
        @Expect(ts.size, 0)
    }

    @TestCase
    func removeLastDrainDescending(): Unit {
        let ts = mkts(1, 5)
        @Expect(drainLast(ts), ArrayList<Int64>([5, 4, 3, 2, 1]))
        @Expect(ts.size, 0)
    }

    @TestCase
    func firstLastAfterRetain(): Unit {
        let ts = mkts(1, 9)
        ts.retain(all: mkhs(3, 7))
        @Expect(ts.first.getOrThrow(), 3)
        @Expect(ts.last.getOrThrow(), 7)
    }

    @TestCase
    func forwardInclExclAfterMutate(): Unit {
        let ts = mkts(1, 9)
        ts.retain(all: mkhs(2, 8))
        let nav1 = ts.forward(4, inclusive: true)
        @Expect(nav1.next().getOrThrow(), 4)
        let nav2 = ts.forward(4, inclusive: false)
        @Expect(nav2.next().getOrThrow(), 5)
    }

    @TestCase
    func keysViewIterateAndSnapshotRemoveAll(): Unit {
        let tm = TreeMap<Int64, Int64>()
        for (i in 1..10) { tm.add(i, i * 10) }
        var count = 0
        for (_k in tm.keys()) { count += 1 }
        @Expect(count, 9)
        tm.add(all: ArrayList<(Int64, Int64)>([(11, 110), (12, 120)]))
        let snap = ArrayList<Int64>()
        for (k in tm.keys()) { snap.add(k) }
        tm.remove(all: snap)
        @Expect(tm.size, 0)
    }

    @TestCase
    func backwardInclusiveDesc(): Unit {
        let tm2 = TreeMap<Int64, Int64>()
        for (i in 1..6) { tm2.add(i, i) }
        let bk = tm2.backward(4, inclusive: true)
        @Expect(bk.next().getOrThrow()[0], 4)
        @Expect(bk.next().getOrThrow()[0], 3)
    }

    @TestCase
    func removeFirstReaddAndEmpty(): Unit {
        let ts = mkts(1, 3)
        ts.removeFirst()
        ts.add(1)
        @Expect(ts.size, 3)
        @Expect(ts.first.getOrThrow(), 1)
        let empty = TreeSet<Int64>()
        @Expect(empty.first.isNone(), true)
        @Expect(empty.last.isNone(), true)
        @Expect(empty.removeFirst().isNone(), true)
    }
}
