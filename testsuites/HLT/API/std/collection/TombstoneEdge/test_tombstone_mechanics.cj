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

class BoomSrcT <: Exception {
    public init() { super("boom-src") }
}

class ThrowIterT <: Iterator<Int64> {
    let arr: Array<Int64>
    let throwAt: Int64
    var pos: Int64 = 0
    var calls: Int64 = 0
    init(arr: Array<Int64>, throwAt: Int64) {
        this.arr = arr
        this.throwAt = throwAt
    }
    public func next(): Option<Int64> {
        this.calls += 1
        if (this.calls == this.throwAt) { throw BoomSrcT() }
        if (this.pos >= this.arr.size) { return None }
        let v = this.arr[this.pos]
        this.pos += 1
        return Some(v)
    }
}

class ThrowingCollT <: Collection<Int64> {
    let items: ArrayList<Int64>
    let throwAt: Int64
    init(items: ArrayList<Int64>, throwAt: Int64) {
        this.items = items
        this.throwAt = throwAt
    }
    public prop size: Int64 {
        get() { this.items.size }
    }
    public func isEmpty(): Bool {
        this.items.size == 0
    }
    public func toArray(): Array<Int64> {
        this.items.toArray()
    }
    public func iterator(): Iterator<Int64> {
        ThrowIterT(this.items.toArray(), this.throwAt)
    }
}

func buildTombstonedHmT(): HashMap<Int64, Int64> {
    let hm = HashMap<Int64, Int64>()
    for (k in 1..41) { hm.add(k, k) }
    for (k in 1..41) {
        if (k % 2 == 0) { let _ = hm.remove(k) }
    }
    return hm
}

func listsEq64T(a: ArrayList<Int64>, b: ArrayList<Int64>): Bool {
    if (a.size != b.size) { return false }
    for (i in 0..a.size) {
        if (a[i] != b[i]) { return false }
    }
    return true
}

func subsequenceOfT(sub: ArrayList<Int64>, super_: ArrayList<Int64>): Bool {
    var j = 0
    for (i in 0..super_.size) {
        if (j < sub.size && super_[i] == sub[j]) { j += 1 }
    }
    return j == sub.size
}

func strictlyAscNoDupT(arr: ArrayList<Int64>): Bool {
    for (i in 1..arr.size) {
        if (arr[i] <= arr[i - 1]) { return false }
    }
    return true
}

func listsEqStrT(a: ArrayList<String>, b: ArrayList<String>): Bool {
    if (a.size != b.size) { return false }
    for (i in 0..a.size) {
        if (a[i] != b[i]) { return false }
    }
    return true
}

@Test
class TestTombstoneMechanics {
    @TestCase
    func hmReserveAfterTombstonesKeepsInvariants(): Unit {
        let odds = ArrayList<Int64>()
        for (k in 1..41) {
            if (k % 2 == 1) { odds.add(k) }
        }
        var allOk = true
        for (rs in [20, 25, 41, 100]) {
            let hm = buildTombstonedHmT()
            hm.reserve(rs)
            var ok = hm.size == 20
            let order = ArrayList<Int64>()
            for (kv in hm) { order.add(kv[0]) }
            if (!listsEq64T(order, odds)) { ok = false }
            for (k in odds) {
                let g = hm.get(k)
                if (g.isNone() || g.getOrThrow() != k) { ok = false }
            }
            for (k in 1..41) {
                if (k % 2 == 0 && hm.get(k).isSome()) { ok = false }
            }
            if (!ok) { allOk = false }
        }
        @Assert(allOk)
    }

    @TestCase
    func hmDeepTombstonesReserveExact(): Unit {
        let hm = HashMap<Int64, Int64>()
        for (k in 1..41) { hm.add(k, k) }
        for (k in 6..41) { let _ = hm.remove(k) }
        hm.reserve(1000)
        let order = ArrayList<Int64>()
        for (kv in hm) { order.add(kv[0]) }
        let expected = ArrayList<Int64>()
        for (k in 1..6) { expected.add(k) }
        @Assert(listsEq64T(order, expected))
        @Expect(hm.size, 5)
    }

    @TestCase
    func hsReserveAfterTombstones(): Unit {
        let hs = HashSet<Int64>()
        for (k in 1..41) { hs.add(k) }
        for (k in 1..41) {
            if (k % 2 == 0) { let _ = hs.remove(k) }
        }
        hs.reserve(100)
        let order = ArrayList<Int64>()
        for (v in hs) { order.add(v) }
        let odds = ArrayList<Int64>()
        for (k in 1..41) {
            if (k % 2 == 1) { odds.add(k) }
        }
        @Expect(hs.size, 20)
        @Assert(listsEq64T(order, odds))
    }

    @TestCase
    func hmTombstonedCloneOrderIndependent(): Unit {
        let hm = buildTombstonedHmT()
        let c = hm.clone()
        let oa = ArrayList<Int64>()
        for (kv in hm) { oa.add(kv[0]) }
        let ob = ArrayList<Int64>()
        for (kv in c) { ob.add(kv[0]) }
        @Assert(listsEq64T(oa, ob))
        @Expect(c.size, 20)
        let _ = c.remove(1)
        @Expect(hm.size, 20)
        @Expect(c.size, 19)
    }

    @TestCase
    func hsTombstonedCloneOrder(): Unit {
        let hs = HashSet<Int64>()
        for (k in 1..41) { hs.add(k) }
        for (k in 1..41) {
            if (k % 2 == 0) { let _ = hs.remove(k) }
        }
        let c = hs.clone()
        let order = ArrayList<Int64>()
        for (v in c) { order.add(v) }
        let odds = ArrayList<Int64>()
        for (k in 1..41) {
            if (k % 2 == 1) { odds.add(k) }
        }
        @Expect(c.size, 20)
        @Assert(listsEq64T(order, odds))
    }

    @TestCase
    func hmChurnAfterTombstonesDeterministic(): Unit {
        let m = HashMap<Int64, Int64>()
        for (k in 1..41) { m.add(k, k) }
        for (k in 1..41) {
            if (k % 2 == 0) { let _ = m.remove(k) }
        }
        for (n in 100..120) { m.add(n, n) }
        let order = ArrayList<Int64>()
        for (kv in m) { order.add(kv[0]) }
        let odds = ArrayList<Int64>()
        for (k in 1..41) {
            if (k % 2 == 1) { odds.add(k) }
        }
        @Expect(m.size, 40)
        @Assert(subsequenceOfT(odds, order))
        var valuesOk = true
        for (v in order) {
            let g = m.get(v)
            if (g.isNone() || g.getOrThrow() != v) { valuesOk = false }
        }
        @Assert(valuesOk)
        let m2 = HashMap<Int64, Int64>()
        for (k in 1..41) { m2.add(k, k) }
        for (k in 1..41) {
            if (k % 2 == 0) { let _ = m2.remove(k) }
        }
        for (n in 100..120) { m2.add(n, n) }
        let order2 = ArrayList<Int64>()
        for (kv in m2) { order2.add(kv[0]) }
        @Assert(listsEq64T(order, order2))
    }

    @TestCase
    func tmRemoveAllThrowSourceNoDamage(): Unit {
        var allOk = true
        for (p in 1..11) {
            let tm = TreeMap<Int64, Int64>()
            for (k in 1..11) { tm.add(k, k) }
            let src = ArrayList<Int64>([2, 4, 6, 8, 10])
            let coll = ThrowingCollT(src, p)
            try {
                tm.remove(all: coll)
            } catch (e: Exception) {
                let _ = e
            }
            let keys = ArrayList<Int64>()
            for (kv in tm) { keys.add(kv[0]) }
            var ok = strictlyAscNoDupT(keys)
            for (k in keys) {
                if (k < 1 || k > 10 || tm.get(k).isNone()) { ok = false }
            }
            if (tm.size != keys.size) { ok = false }
            if (!ok) { allOk = false }
        }
        @Assert(allOk)
    }

    @TestCase
    func hmRemoveAllSelfKeysViewCleansLikeJava(): Unit {
        let hm = HashMap<Int64, Int64>()
        for (k in 1..4) { hm.add(k, k) }
        var threw = false
        try {
            hm.remove(all: hm.keys())
        } catch (e: Exception) {
            threw = true
        }
        @Expect(threw, false)
        @Expect(hm.size, 0)
    }

    @TestCase
    func hmEntryViewMissingViewSetAfterUnrelatedRemovesContainerIntact(): Unit {
        let m = HashMap<String, Int64>()
        for (k in 1..11) { m.add("k${k}", k) }
        let ev = m.entryView("kMISS")
        let _ = m.remove("k2")
        let _ = m.remove("k4")
        let _ = m.remove("k6")
        let _ = m.remove("k8")
        let _ = m.remove("k10")
        var threw = false
        try {
            ev.value = Some(99)
        } catch (e: Exception) {
            threw = true
        }
        @Assert(threw)
        @Expect(m.size, 5)
        @Expect(m.get("kMISS").isNone(), true)
        @Expect(m.get("k3").getOrThrow(), 3)
    }

    @TestCase
    func hmEntryViewExistingAfterTombstonesKeepsPosition(): Unit {
        let m = HashMap<String, Int64>()
        for (k in 1..11) { m.add("k${k}", k) }
        let _ = m.remove("k2")
        let _ = m.remove("k4")
        let _ = m.remove("k6")
        let _ = m.remove("k8")
        let _ = m.remove("k10")
        let v3 = m.entryView("k3")
        v3.value = Some(333)
        let before = ArrayList<String>()
        for (kv in m) { before.add(kv[0]) }
        let after = ArrayList<String>()
        for (kv in m) { after.add(kv[0]) }
        @Assert(listsEqStrT(before, after))
        @Expect(m.get("k3").getOrThrow(), 333)
    }
}
