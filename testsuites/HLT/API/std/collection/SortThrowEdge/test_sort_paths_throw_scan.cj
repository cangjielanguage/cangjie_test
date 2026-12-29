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
var boomArmed = false

func boomKeyAt(n: Int64): (Int64) -> Int64 {
    return { x =>
        calls += 1
        if (calls >= n) { throw Boom() }
        return x * 2
    }
}

func boomCmpAt(n: Int64): (Int64, Int64) -> Ordering {
    return { x, y =>
        calls += 1
        if (calls >= n) { throw Boom() }
        if (x < y) { return Ordering.LT }
        if (x > y) { return Ordering.GT }
        return Ordering.EQ
    }
}

func boomLessAt(n: Int64): (Int64, Int64) -> Bool {
    return { x, y =>
        calls += 1
        if (calls >= n) { throw Boom() }
        return x < y
    }
}

func boomKeyAlways(x: Int64): Int64 {
    calls += 1
    throw Boom()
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

class BoomKey <: Comparable<BoomKey> {
    let v: Int64
    init(v: Int64) {
        this.v = v
    }
    public func compare(other: BoomKey): Ordering {
        if (boomArmed && (this.v == 2 || other.v == 2)) { throw IllegalArgumentException("boom on 2") }
        if (this.v < other.v) { return Ordering.LT }
        if (this.v > other.v) { return Ordering.GT }
        return Ordering.EQ
    }
}

class WrapKey <: Comparable<WrapKey> {
    let v: Int64
    init(v: Int64) {
        this.v = v
    }
    public func compare(other: WrapKey): Ordering {
        let a = this.v % 256
        let b = other.v % 256
        if (a < b) { return Ordering.LT }
        if (a > b) { return Ordering.GT }
        return Ordering.EQ
    }
}

class BoomValIter <: Iterator<Int64> {
    var n: Int64 = 0
    public func next(): Option<Int64> {
        n += 1
        if (n >= 4) { throw Boom() }
        return Some(n)
    }
}

class BoomValColl <: Iterable<Int64> {
    public func iterator(): Iterator<Int64> {
        BoomValIter()
    }
}

class BoomPairIter <: Iterator<(Int64, Int64)> {
    var n: Int64 = 0
    public func next(): Option<(Int64, Int64)> {
        n += 1
        if (n >= 4) { throw Boom() }
        return Some((n, n * 10))
    }
}

class BoomPairColl <: Iterable<(Int64, Int64)> {
    public func iterator(): Iterator<(Int64, Int64)> {
        BoomPairIter()
    }
}

class BoomStr <: ToString {
    let v: Int64
    init(v: Int64) {
        this.v = v
    }
    public func toString(): String {
        calls += 1
        if (calls >= 3) { throw Boom() }
        return "${v}"
    }
}

@Test
class TestSortPathsThrowScan {
    @TestCase
    func keyStableThrowAt3Multiset(): Unit {
        let a = ArrayList<Int64>([5, 1, 4, 2, 3])
        calls = 0
        try { sort(a, key: boomKeyAt(3), stable: true) } catch (e: Exception) { }
        @Expect(multisetOk(a, ArrayList<Int64>([5, 1, 4, 2, 3])), true)
    }

    @TestCase
    func keyUnstableThrowMultiset(): Unit {
        let a = ArrayList<Int64>([5, 1, 4, 2, 3])
        calls = 0
        try { sort(a, key: boomKeyAt(3), stable: false) } catch (e: Exception) { }
        @Expect(multisetOk(a, ArrayList<Int64>([5, 1, 4, 2, 3])), true)
    }

    @TestCase
    func keyDescendingThrowAt3Multiset(): Unit {
        let a = ArrayList<Int64>([5, 1, 4, 2, 3])
        calls = 0
        try { sort(a, key: boomKeyAt(3), stable: true, descending: true) } catch (e: Exception) { }
        @Expect(multisetOk(a, ArrayList<Int64>([5, 1, 4, 2, 3])), true)
    }

    @TestCase
    func keyAscendingThrowAt5Multiset(): Unit {
        let a = ArrayList<Int64>([5, 1, 4, 2, 3])
        calls = 0
        var threw = false
        try { sort(a, key: boomKeyAt(5), stable: true) } catch (e: Exception) { threw = true }
        @Expect(threw, true)
        @Expect(a.size, 5)
    }

    @TestCase
    func byDescendingThrowAt3Multiset(): Unit {
        let a = ArrayList<Int64>([5, 1, 4, 2, 3])
        calls = 0
        var threw = false
        try { sort(a, by: boomCmpAt(3), stable: true, descending: true) } catch (e: Exception) { threw = true }
        @Expect(threw, true)
        @Expect(a.size, 5)
    }

    @TestCase
    func byDescendingThrowAt4Multiset(): Unit {
        let a = ArrayList<Int64>([5, 1, 4, 2, 3])
        calls = 0
        try { sort(a, by: boomCmpAt(4), stable: true, descending: true) } catch (e: Exception) { }
        @Expect(multisetOk(a, ArrayList<Int64>([5, 1, 4, 2, 3])), true)
    }

    @TestCase
    func arrayKeyThrowFirstCallMultiset(): Unit {
        let arr: Array<Int64> = [5, 1, 4, 2, 3]
        calls = 9999999
        try { sort(arr, key: boomKeyAt(3), stable: true) } catch (e: Exception) { }
        let w = ArrayList<Int64>()
        for (x in arr) { w.add(x) }
        @Expect(multisetOk(w, ArrayList<Int64>([5, 1, 4, 2, 3])), true)
    }

    @TestCase
    func alwaysThrowKeyContainerReusable(): Unit {
        let a = ArrayList<Int64>([5, 1, 4, 2, 3])
        calls = 0
        try { sort(a, key: boomKeyAlways, stable: true) } catch (e: Exception) { }
        a.add(6)
        @Expect(a.size, 6)
        @Expect(a[0], 5)
    }

    @TestCase
    func n60KeyUnstableThrowMultiset(): Unit {
        let a = ArrayList<Int64>()
        for (i in 0..60) { a.add((i * 37) % 61) }
        let want = a.clone()
        calls = 0
        try { sort(a, key: boomKeyAt(3), stable: false) } catch (e: Exception) { }
        @Expect(multisetOk(a, want), true)
    }

    @TestCase
    func lessThanThrowStableMultiset(): Unit {
        let a = ArrayList<Int64>([5, 1, 4, 2, 3])
        calls = 0
        try { sort(a, lessThan: boomLessAt(3), stable: true) } catch (e: Exception) { }
        @Expect(multisetOk(a, ArrayList<Int64>([5, 1, 4, 2, 3])), true)
    }

    @TestCase
    func collectArrayListThrowPropagates(): Unit {
        let bc = BoomValColl()
        var threw = false
        try { let _ = collectArrayList(bc) } catch (e: Exception) { threw = true }
        @Expect(threw, true)
    }

    @TestCase
    func collectHashMapThrowPropagates(): Unit {
        let bpc = BoomPairColl()
        var threw = false
        try { let _ = collectHashMap(bpc) } catch (e: Exception) { threw = true }
        @Expect(threw, true)
    }

    @TestCase
    func collectStringThrowPropagates(): Unit {
        let strs = ArrayList<BoomStr>()
        for (i in 1..4) { strs.add(BoomStr(i)) }
        let cs = collectString<BoomStr>(delimiter: ",")
        calls = 0
        var threw = false
        try { let _ = cs(strs) } catch (e: Exception) { threw = true }
        @Expect(threw, true)
    }

    @TestCase
    func treeMapCompareThrowLeavesMapIntact(): Unit {
        let tm = TreeMap<BoomKey, Int64>()
        boomArmed = false
        tm.add(BoomKey(1), 1)
        tm.add(BoomKey(3), 3)
        tm.add(BoomKey(4), 4)
        tm.add(BoomKey(5), 5)
        boomArmed = true
        var threwGet = false
        var threwRemove = false
        var threwFwd = false
        try { let _ = tm.get(BoomKey(2)) } catch (e: Exception) { threwGet = true }
        try { let _ = tm.remove(BoomKey(2)) } catch (e: Exception) { threwRemove = true }
        try {
            let it = tm.forward(BoomKey(2), inclusive: false)
            let _ = it.next()
        } catch (e: Exception) { threwFwd = true }
        boomArmed = false
        @Expect(threwGet, true)
        @Expect(threwRemove, true)
        @Expect(threwFwd, true)
        @Expect(tm.size, 4)
        @Expect(tm.get(BoomKey(1)).getOrThrow(), 1)
        @Expect(tm.get(BoomKey(5)).getOrThrow(), 5)
    }

    @TestCase
    func treeMapWithBoomKeyFirstLastRemoveIntact(): Unit {
        let tm2 = TreeMap<BoomKey, Int64>()
        boomArmed = false
        tm2.add(BoomKey(1), 1)
        tm2.add(BoomKey(2), 2)
        tm2.add(BoomKey(3), 3)
        boomArmed = true
        var threwRemoveBoom = false
        var threwRemove3 = false
        try { let _ = tm2.remove(BoomKey(2)) } catch (e: Exception) { threwRemoveBoom = true }
        try { let _ = tm2.remove(BoomKey(3)) } catch (e: Exception) { threwRemove3 = true }
        boomArmed = false
        @Expect(threwRemoveBoom, true)
        @Expect(threwRemove3, true)
        @Expect(tm2.size, 3)
        @Expect(tm2.get(BoomKey(1)).getOrThrow(), 1)
        @Expect(tm2.get(BoomKey(3)).getOrThrow(), 3)
    }

    @TestCase
    func treeSetCompareThrowIntact(): Unit {
        let ts = TreeSet<BoomKey>()
        boomArmed = false
        ts.add(BoomKey(1))
        ts.add(BoomKey(3))
        ts.add(BoomKey(4))
        boomArmed = true
        var threw = false
        try { let _ = ts.contains(BoomKey(2)) } catch (e: Exception) { threw = true }
        boomArmed = false
        @Expect(threw, true)
        @Expect(ts.size, 3)
        @Expect(ts.contains(BoomKey(1)), true)
        @Expect(ts.contains(BoomKey(4)), true)
    }

    @TestCase
    func treeSetIterateWithBoomKeyNoThrow(): Unit {
        let ts2 = TreeSet<BoomKey>()
        boomArmed = false
        ts2.add(BoomKey(1))
        ts2.add(BoomKey(2))
        ts2.add(BoomKey(3))
        boomArmed = true
        var cnt = 0
        var threw = false
        try {
            let it = ts2.iterator()
            while (true) {
                let n = it.next()
                if (n.isNone()) { break }
                cnt += 1
            }
        } catch (e: Exception) { threw = false }
        boomArmed = false
        @Expect(threw, false)
        @Expect(cnt, 3)
        @Expect(ts2.size, 3)
    }

    @TestCase
    func wrapKeyEqClusterLastWins(): Unit {
        let tm3 = TreeMap<WrapKey, Int64>()
        tm3.add(WrapKey(0), 1)
        tm3.add(WrapKey(64), 2)
        tm3.add(WrapKey(128), 3)
        tm3.add(WrapKey(192), 4)
        tm3.add(WrapKey(256), 5)
        tm3.add(WrapKey(320), 6)
        tm3.add(WrapKey(384), 7)
        @Expect(tm3.size, 4)
        @Expect(tm3.get(WrapKey(0)).getOrThrow(), 5)
        @Expect(tm3.get(WrapKey(64)).getOrThrow(), 6)
        @Expect(tm3.get(WrapKey(128)).getOrThrow(), 7)
        @Expect(tm3.get(WrapKey(192)).getOrThrow(), 4)
        var cnt = 0
        for (kv in tm3) { cnt += 1 }
        @Expect(cnt, 4)
    }

    @TestCase
    func int64OverflowSubtractionComparatorMultiset(): Unit {
        let a = ArrayList<Int64>([3, Int64.Max, Int64.Min, 1, 5])
        let want = ArrayList<Int64>([3, Int64.Max, Int64.Min, 1, 5])
        var threw = false
        try {
            sort(a, lessThan: { x, y => (x - y) < 0 }, stable: true)
        } catch (e: Exception) { threw = true }
        @Expect(threw, true)
        @Expect(multisetOk(a, want), true)
    }
}
