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
import std.collection.concurrent.*
import std.unittest.*
import std.unittest.testmacro.*

class Boom <: Exception {
    public init() {
        super("boom")
    }
}

class PredTracker {
    var calls = 0
    var throwAt = 0
    let approved = HashSet<Int64>()
    let rejected = HashSet<Int64>()
    func reset(p: Int64): Unit {
        calls = 0
        throwAt = p
        approved.clear()
        rejected.clear()
    }
    func hit(x: Int64): Bool {
        calls += 1
        if (throwAt > 0 && calls >= throwAt) { throw Boom() }
        if (x % 2 == 0) {
            approved.add(x)
            return true
        }
        rejected.add(x)
        return false
    }
}

func survivorsOk(tracker: PredTracker, survivors: HashSet<Int64>, sizeNow: Int64, iterCnt: Int64, n: Int64): Bool {
    for (r in tracker.rejected) {
        if (!survivors.contains(r)) { return false }
    }
    var removedCnt = 0
    for (x in tracker.approved) {
        if (!survivors.contains(x)) { removedCnt += 1 }
    }
    for (s in survivors) {
        if (s < 0 || s >= n) { return false }
    }
    if (survivors.size != sizeNow) { return false }
    if (iterCnt != sizeNow) { return false }
    if (removedCnt > tracker.approved.size) { return false }
    return true
}

func collectSet(it: Iterator<Int64>, cap: Int64): HashSet<Int64> {
    let s = HashSet<Int64>()
    var c = 0
    try {
        while (c < cap) {
            let n = it.next()
            if (n.isNone()) { break }
            s.add(n.getOrThrow())
            c += 1
        }
    } catch (e: Exception) { }
    return s
}

class IntBox {
    var v: Int64 = 0
}

@Test
class TestRemoveIfThrowSweep {
    @TestCase
    func arrayListRemoveIfSweepNoCorruption(): Unit {
        for (n in [6, 7, 8, 9, 10, 16, 17]) {
            for (p in 1..n * 2 + 2) {
                let tr = PredTracker()
                tr.reset(p)
                let al = ArrayList<Int64>()
                for (i in 0..n) { al.add(i) }
                var threw = false
                try { al.removeIf({ x => tr.hit(x) }) } catch (e: Boom) { threw = true }
                if (p <= n) { @Expect(threw, true) }
                var cnt = 0
                for (_x in al) { cnt += 1 }
                @Expect(cnt, al.size)
            }
        }
    }

    @TestCase
    func linkedListRemoveIfSweepNoCorruption(): Unit {
        let n: Int64 = 8
        for (p in 1..13) {
            let tr = PredTracker()
            tr.reset(p)
            let ll = LinkedList<Int64>()
            for (i in 0..n) { ll.addLast(i) }
            try { ll.removeIf({ x => tr.hit(x) }) } catch (e: Exception) { }
            let surv = collectSet(ll.iterator(), n * 2)
            var cnt = 0
            for (x in ll) { cnt += 1 }
            @Expect(survivorsOk(tr, surv, ll.size, cnt, n), true)
        }
    }

    @TestCase
    func hashSetRemoveIfSweepNoCorruption(): Unit {
        let n: Int64 = 8
        for (p in 1..13) {
            let tr = PredTracker()
            tr.reset(p)
            let hs = HashSet<Int64>()
            for (i in 0..n) { hs.add(i) }
            try { hs.removeIf({ x => tr.hit(x) }) } catch (e: Exception) { }
            let surv = collectSet(hs.iterator(), n * 2)
            var cnt = 0
            for (x in hs) { cnt += 1 }
            @Expect(survivorsOk(tr, surv, hs.size, cnt, n), true)
        }
    }

    @TestCase
    func treeSetRemoveIfSweepNoCorruption(): Unit {
        let n: Int64 = 8
        for (p in 1..13) {
            let tr = PredTracker()
            tr.reset(p)
            let ts = TreeSet<Int64>()
            for (i in 0..n) { ts.add(i) }
            try { ts.removeIf({ x => tr.hit(x) }) } catch (e: Exception) { }
            let surv = collectSet(ts.iterator(), n * 2)
            var cnt = 0
            for (x in ts) { cnt += 1 }
            @Expect(survivorsOk(tr, surv, ts.size, cnt, n), true)
        }
    }

    @TestCase
    func hashMapRemoveIfSweepNoCorruption(): Unit {
        let n: Int64 = 8
        for (p in 1..13) {
            let tr = PredTracker()
            tr.reset(p)
            let hm = HashMap<Int64, Int64>()
            for (i in 0..n) { hm.add(i, i * 10) }
            try { hm.removeIf({ k, v => tr.hit(k) }) } catch (e: Exception) { }
            let survK = HashSet<Int64>()
            var cnt = 0
            for (kv in hm) { survK.add(kv[0]); cnt += 1 }
            @Expect(survivorsOk(tr, survK, hm.size, cnt, n), true)
        }
    }

    @TestCase
    func treeMapRemoveIfSweepNoCorruption(): Unit {
        let n: Int64 = 8
        for (p in 1..13) {
            let tr = PredTracker()
            tr.reset(p)
            let tm = TreeMap<Int64, Int64>()
            for (i in 0..n) { tm.add(i, i * 10) }
            try { tm.removeIf({ k, v => tr.hit(k) }) } catch (e: Exception) { }
            let survK = HashSet<Int64>()
            var cnt = 0
            for (kv in tm) { survK.add(kv[0]); cnt += 1 }
            @Expect(survivorsOk(tr, survK, tm.size, cnt, n), true)
        }
    }

    @TestCase
    func forEachThrowContainersIntact(): Unit {
        for (p in 1..13) {
            let al = ArrayList<Int64>([1, 2, 3, 4, 5, 6, 7, 8])
            let cc = IntBox()
            try {
                al.forEach({ x => cc.v += 1; if (cc.v >= p) { throw Boom() } })
            } catch (e: Exception) { }
            @Expect(al.size, 8)
            let ll = LinkedList<Int64>([1, 2, 3, 4, 5, 6, 7, 8])
            let cc2 = IntBox()
            try {
                ll.forEach({ x => cc2.v += 1; if (cc2.v >= p) { throw Boom() } })
            } catch (e: Exception) { }
            @Expect(ll.size, 8)
            let hm = HashMap<Int64, Int64>()
            for (i in 1..9) { hm.add(i, i * 10) }
            let cc3 = IntBox()
            try {
                hm.forEach({ k, v => cc3.v += 1; if (cc3.v >= p) { throw Boom() } })
            } catch (e: Exception) { }
            @Expect(hm.size, 8)
        }
    }

    @TestCase
    func functionalCallbacksOriginalIntact(): Unit {
        for (p in 1..10) {
            let al = ArrayList<Int64>([1, 2, 3, 4, 5, 6, 7, 8])
            let cc = IntBox()
            var threw = false
            try {
                let _ = al.filter({ x => cc.v += 1; if (cc.v >= p) { throw Boom() }; x % 2 == 0 })
            } catch (e: Exception) { threw = true }
            @Expect(threw, p <= 8)
            @Expect(al.size, 8)
            let hm = HashMap<Int64, Int64>()
            for (i in 1..9) { hm.add(i, i * 10) }
            let cc2 = IntBox()
            var threw2 = false
            try {
                let _ = hm.mapValues({ k, v => cc2.v += 1; if (cc2.v >= p) { throw Boom() }; v * 2 })
            } catch (e: Exception) { threw2 = true }
            @Expect(threw2, p <= 8)
            @Expect(hm.size, 8)
        }
    }

    @TestCase
    func chmEntryViewSetThenThrowNotPersisted(): Unit {
        let chm = ConcurrentHashMap<Int64, Int64>()
        for (i in 1..9) { chm.add(i, i * 10) }
        for (p in 1..9) {
            try {
                chm.entryView(p, { ev => ev.value = Some(999); throw Boom() })
            } catch (e: Exception) { }
            @Expect(chm.get(p).getOrThrow(), p * 10)
        }
    }

    @TestCase
    func removeIfBaselineEvensRemoved(): Unit {
        let tr = PredTracker()
        tr.reset(0)
        let al = ArrayList<Int64>()
        for (i in 0..8) { al.add(i) }
        al.removeIf({ x => tr.hit(x) })
        @Expect(al.size, 4)
        @Expect(al.contains(0), false)
        @Expect(al.contains(1), true)
    }
}
