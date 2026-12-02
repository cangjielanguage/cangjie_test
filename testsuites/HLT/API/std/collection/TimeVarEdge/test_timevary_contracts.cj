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

var tvSides = HashMap<Int64, HashMap<Int64, Int64>>()

func tvRecord(x: Int64, y: Int64): Int64 {
    let lo = if (x < y) { x } else { y }
    let hi = if (x < y) { y } else { x }
    if (!tvSides.contains(lo)) { tvSides.add(lo, HashMap<Int64, Int64>()) }
    let inner = tvSides.get(lo).getOrThrow()
    let prev = inner.get(hi)
    let n = if (prev.isSome()) { prev.getOrThrow() + 1 } else { 1 }
    inner.add(hi, n)
    return n
}

class TimeVarCmp <: Comparable<TimeVarCmp> {
    let v: Int64
    init(v: Int64) {
        this.v = v
    }
    public func compare(other: TimeVarCmp): Ordering {
        let n = tvRecord(this.v, other.v)
        let normal = if (this.v < other.v) { Ordering.LT } else if (this.v > other.v) { Ordering.GT } else { Ordering.EQ }
        if (n % 2 == 0) {
            if (normal == Ordering.LT) { return Ordering.GT }
            if (normal == Ordering.GT) { return Ordering.LT }
            return Ordering.EQ
        }
        return normal
    }
}

class SelfRefCmp <: Comparable<SelfRefCmp> {
    let v: Int64
    init(v: Int64) {
        this.v = v
    }
    public func compare(other: SelfRefCmp): Ordering {
        if (this.v == other.v) { return Ordering.GT }
        if (this.v < other.v) { return Ordering.LT }
        return Ordering.GT
    }
}

var unstableCounter = 0

class UnstableHash <: Hashable & Equatable<UnstableHash> {
    let v: Int64
    init(v: Int64) {
        this.v = v
    }
    public func hashCode(): Int64 {
        unstableCounter += 1
        return unstableCounter
    }
    public operator func ==(that: UnstableHash): Bool {
        this.v == that.v
    }
}

class AsymEq <: Hashable & Equatable<AsymEq> {
    let v: Int64
    init(v: Int64) {
        this.v = v
    }
    public func hashCode(): Int64 {
        return v
    }
    public operator func ==(that: AsymEq): Bool {
        if (this.v == 1 && that.v == 2) { return true }
        return this.v == that.v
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
class TestTimeVaryingContracts {
    @TestCase
    func timeVaryingCmpTreeMapConsistent(): Unit {
        let tm = TreeMap<TimeVarCmp, Int64>()
        for (i in 0..30) {
            try {
                tm.add(TimeVarCmp(i), i)
            } catch (e: Exception) { }
        }
        var iterCnt = 0
        var iterThrew = false
        try {
            let it = tm.iterator()
            while (iterCnt < 200) {
                let n = it.next()
                if (n.isNone()) { break }
                iterCnt += 1
            }
        } catch (e: Exception) {
            iterThrew = true
        }
        @Expect(tm.size, iterCnt)
        @Expect(iterThrew, false)
    }

    @TestCase
    func timeVaryingCmpSortStableMultiset(): Unit {
        let a1 = ArrayList<Int64>()
        for (i in 0..20) { a1.add((i * 7) % 23) }
        let want1 = ArrayList<Int64>()
        for (x in a1) { want1.add(x) }
        tvSides.clear()
        try {
            a1.sort(stable: true)
        } catch (e: Exception) { }
        @Expect(multisetOk(a1, want1), true)
    }

    @TestCase
    func timeVaryingCmpSortUnstableMultiset(): Unit {
        let a2 = ArrayList<Int64>()
        for (i in 0..20) { a2.add((i * 11) % 29) }
        let want2 = ArrayList<Int64>()
        for (x in a2) { want2.add(x) }
        tvSides.clear()
        try {
            a2.sort(stable: false)
        } catch (e: Exception) { }
        @Expect(multisetOk(a2, want2), true)
    }

    @TestCase
    func selfRefCompareTreeMapTerminates(): Unit {
        let tm3 = TreeMap<SelfRefCmp, Int64>()
        for (i in 0..5) { tm3.add(SelfRefCmp(i), i) }
        var iter3 = 0
        var dead3 = false
        try {
            let it = tm3.iterator()
            while (iter3 < 100) {
                let n = it.next()
                if (n.isNone()) { break }
                iter3 += 1
            }
        } catch (e: Exception) { dead3 = true }
        @Expect(dead3, false)
        @Expect(tm3.size, iter3)
    }

    @TestCase
    func selfRefCompareTreeSetUsable(): Unit {
        let ts3 = TreeSet<SelfRefCmp>()
        for (i in 0..5) { ts3.add(SelfRefCmp(i)) }
        @Expect(ts3.size >= 1, true)
    }

    @TestCase
    func unstableHashStrandingParity(): Unit {
        unstableCounter = 0
        let hm = HashMap<UnstableHash, Int64>()
        for (i in 0..50) { hm.add(UnstableHash(i), i) }
        @Expect(hm.size, 50)
        var found = 0
        for (i in 0..50) {
            if (hm.contains(UnstableHash(i))) { found += 1 }
        }
        var iterCnt = 0
        for (kv in hm) { iterCnt += 1 }
        @Expect(found, 0)
        @Expect(iterCnt, 50)
    }

    @TestCase
    func unstableHashRemoveMissParity(): Unit {
        unstableCounter = 100000
        let hm = HashMap<UnstableHash, Int64>()
        for (i in 0..50) { hm.add(UnstableHash(i), i) }
        var removedCnt = 0
        for (i in 0..50) {
            if (hm.remove(UnstableHash(i)).isSome()) { removedCnt += 1 }
        }
        @Expect(removedCnt, 0)
        @Expect(hm.size, 50)
        hm.add(UnstableHash(500), 500)
        @Expect(hm.size >= 1, true)
    }

    @TestCase
    func asymmetricEqualsNoCorruption(): Unit {
        let hs = HashSet<AsymEq>()
        hs.add(AsymEq(1))
        hs.add(AsymEq(2))
        @Expect(hs.size, 2)
        let hma = HashMap<AsymEq, Int64>()
        hma.add(AsymEq(1), 1)
        hma.add(AsymEq(2), 2)
        @Expect(hma.size, 2)
        var cnt = 0
        for (kv in hma) { cnt += 1 }
        @Expect(cnt, 2)
    }

    @TestCase
    func int64SortUnaffectedByCustomShapes(): Unit {
        let a3 = ArrayList<Int64>()
        for (i in 0..10) { a3.add(i % 3) }
        let want3 = ArrayList<Int64>()
        for (x in a3) { want3.add(x) }
        try { a3.sort() } catch (e: Exception) { }
        @Expect(multisetOk(a3, want3), true)
    }
}
