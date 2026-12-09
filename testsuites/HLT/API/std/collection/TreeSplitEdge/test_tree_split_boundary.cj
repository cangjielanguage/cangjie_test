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

class RngT {
    var s: Int64
    init(seed: Int64) {
        this.s = seed % 2147483647
        if (this.s <= 0) {
            this.s += 2147483646
        }
    }
    func next(): Int64 {
        this.s = (this.s * 48271) % 2147483647
        return this.s
    }
    func below(bound: Int64): Int64 {
        if (bound <= 0) { return 0 }
        return this.next() % bound
    }
}

func iterAscT(tm: TreeMap<Int64, Int64>, oracle: ArrayList<Int64>): Bool {
    if (tm.size != oracle.size) { return false }
    var i = 0
    for (kv in tm) {
        if (kv[0] != oracle.get(i).getOrThrow() || kv[1] != kv[0] * 3) { return false }
        i += 1
    }
    return i == oracle.size
}

func iterDescT(tm: TreeMap<Int64, Int64>, fromKey: Int64, oracleTail: ArrayList<Int64>): Bool {
    var i = 0
    for (kv in tm.backward(fromKey, inclusive: true)) {
        if (i >= oracleTail.size) { return false }
        if (kv[0] != oracleTail.get(i).getOrThrow() || kv[1] != kv[0] * 3) { return false }
        i += 1
    }
    return i == oracleTail.size
}

func cloneBidirT(tm: TreeMap<Int64, Int64>): Bool {
    let cp = tm.clone()
    if (cp.size != tm.size) { return false }
    let o = ArrayList<Int64>()
    for (kv in tm) { o.add(kv[0]) }
    var i = 0
    for (kv in cp) {
        if (i >= o.size || kv[0] != o.get(i).getOrThrow()) { return false }
        i += 1
    }
    return i == o.size
}

func sortedRangeT(from: Int64, to: Int64): ArrayList<Int64> {
    let o = ArrayList<Int64>()
    for (k in from..to + 1) { o.add(k) }
    return o
}

@Test
class TestTreeSplitBoundary {
    @TestCase
    func descBuild200AscExact(): Unit {
        let tm = TreeMap<Int64, Int64>()
        for (k in 0..200) { tm.add(200 - k, (200 - k) * 3) }
        @Expect(iterAscT(tm, sortedRangeT(1, 200)), true)
        @Expect(tm.first.getOrThrow()[0], 1)
        @Expect(tm.last.getOrThrow()[0], 200)
    }

    @TestCase
    func descBuildCloneEvery7(): Unit {
        var ok = true
        let tm = TreeMap<Int64, Int64>()
        for (k in 0..200) {
            tm.add(200 - k, (200 - k) * 3)
            if ((200 - k) % 7 == 0) {
                if (!cloneBidirT(tm)) { ok = false }
            }
        }
        @Expect(ok, true)
    }

    @TestCase
    func descBuildDrainAscFirstLast(): Unit {
        var ok = true
        let tm = TreeMap<Int64, Int64>()
        for (k in 0..200) { tm.add(200 - k, (200 - k) * 3) }
        for (k in 1..201) {
            let _ = tm.remove(k)
            if (k % 25 == 0 && k < 200) {
                if (tm.first.getOrThrow()[0] != k + 1 || tm.last.getOrThrow()[0] != 200) { ok = false }
            }
        }
        @Expect(tm.size, 0)
        @Expect(ok, true)
    }

    @TestCase
    func ascBuildCloneHalfDrainDesc(): Unit {
        var ok = true
        let tm = TreeMap<Int64, Int64>()
        for (k in 1..201) { tm.add(k, k * 3) }
        if (!cloneBidirT(tm)) { ok = false }
        for (k in 0..200) {
            let _ = tm.remove(200 - k)
            if (k % 25 == 0 && k > 0) {
                if (tm.last.getOrThrow()[0] != 200 - k - 1) { ok = false }
            }
        }
        @Expect(tm.size, 0)
        @Expect(ok, true)
    }

    @TestCase
    func backwardMarksAfterSplits(): Unit {
        var ok = true
        let tm = TreeMap<Int64, Int64>()
        for (k in 0..128) { tm.add(128 - k, (128 - k) * 3) }
        for (m in [16, 32, 64, 96, 128]) {
            let tail = ArrayList<Int64>()
            for (i in 0..m) { tail.add(m - i) }
            if (!iterDescT(tm, m, tail)) { ok = false }
        }
        @Expect(ok, true)
    }

    @TestCase
    func sparseMergeNavReadd(): Unit {
        var ok = true
        let tm = TreeMap<Int64, Int64>()
        for (k in 0..128) { tm.add(k, k * 3) }
        for (k in 0..128) {
            if (k % 2 == 0) {
                let _ = tm.remove(k)
            }
        }
        let odds = ArrayList<Int64>()
        for (k in 0..128) {
            if (k % 2 == 1) { odds.add(k) }
        }
        var i6 = 0
        for (kv in tm) {
            if (kv[0] != odds.get(i6).getOrThrow()) { ok = false }
            i6 += 1
        }
        @Expect(i6, 64)
        for (m in [9, 25, 41, 57, 73, 89, 105, 121]) {
            let tail = ArrayList<Int64>()
            for (i in 0..m) {
                let k = m - i
                if (k % 2 == 1 && k >= 1) { tail.add(k) }
            }
            if (!iterDescT(tm, m, tail)) { ok = false }
        }
        let evens = ArrayList<Int64>()
        for (i in 0..64) { evens.add(i * 2) }
        let rng = RngT(666)
        for (i in 0..63) {
            let j = i + rng.below(64 - i)
            let tmp = evens.get(i).getOrThrow()
            evens[i] = evens.get(j).getOrThrow()
            evens[j] = tmp
        }
        for (i in 0..64) {
            let k = evens.get(i).getOrThrow()
            tm.add(k, k * 3)
        }
        @Expect(iterAscT(tm, sortedRangeT(0, 127)), true)
        @Expect(cloneBidirT(tm), true)
        @Expect(ok, true)
    }

    @TestCase
    func heavyMerge512To12(): Unit {
        var ok = true
        let tm = TreeMap<Int64, Int64>()
        for (k in 0..512) { tm.add(k, k * 3) }
        let rng = RngT(666)
        let removedSet = HashSet<Int64>()
        while (removedSet.size < 500) {
            let k = rng.below(512)
            if (removedSet.add(k)) {
                let _ = tm.remove(k)
            }
        }
        @Expect(tm.size, 12)
        var prev: ?Int64 = None
        for (kv in tm) {
            if (let Some(p) <- prev) {
                if (kv[0] <= p) { ok = false }
            }
            prev = Some(kv[0])
        }
        let cp = tm.clone()
        let _ = cp.add(1000, 3000)
        @Expect(tm.get(1000).isSome(), false)
        @Expect(cp.size, 13)
        let rng2 = RngT(666)
        let refill = HashSet<Int64>()
        while (refill.size < 500) {
            let k = rng2.below(512)
            if (refill.add(k)) {
                tm.add(k, k * 3)
            }
        }
        @Expect(iterAscT(tm, sortedRangeT(0, 511)), true)
        @Expect(ok, true)
    }

    @TestCase
    func treeSetDescDrain(): Unit {
        var ok = true
        let ts = TreeSet<Int64>()
        for (k in 0..128) { ts.add(128 - k) }
        var cnt = 0
        for (k in 1..129) {
            let _ = ts.remove(k)
            cnt += 1
            if (cnt % 16 == 0 && ts.size > 0) {
                if (ts.first.getOrThrow() != k + 1) { ok = false }
            }
        }
        @Expect(ts.size, 0)
        @Expect(ok, true)
    }

    @TestCase
    func treeSetCloneEvery16(): Unit {
        var ok = true
        let ts = TreeSet<Int64>()
        for (k in 1..129) {
            ts.add(k)
            if (k % 16 == 0) {
                let cp = ts.clone()
                if (cp.size != ts.size) { ok = false }
                let _ = cp.add(5000 + k)
                if (ts.contains(5000 + k)) { ok = false }
            }
        }
        @Expect(ok, true)
    }

    @TestCase
    func smallNodeSweep1To24(): Unit {
        var ok = true
        for (n in 1..25) {
            let tm = TreeMap<Int64, Int64>()
            for (k in 1..n + 1) { tm.add(k, k * 3) }
            if (!cloneBidirT(tm)) { ok = false }
            for (_ in 1..n + 1) {
                if (tm.removeFirst().isNone()) { ok = false }
            }
            if (tm.size != 0 || tm.first.isSome()) { ok = false }
            for (k in 1..n + 1) { tm.add(k, k * 3) }
            if (!iterAscT(tm, sortedRangeT(1, n))) { ok = false }
        }
        @Expect(ok, true)
    }

    @TestCase
    func sixthInsertAllPositions(): Unit {
        var ok = true
        for (pos in 0..6) {
            let tm = TreeMap<Int64, Int64>()
            let base: ArrayList<Int64> = ArrayList<Int64>()
            for (k in 0..5) { base.add(10 + k * 10) }
            for (k in base) { tm.add(k, k * 3) }
            let sixth = 10 + pos * 10 - 1
            tm.add(sixth, sixth * 3)
            let oracle = ArrayList<Int64>()
            var inserted = false
            for (k in base) {
                if (!inserted && sixth < k) {
                    oracle.add(sixth)
                    inserted = true
                }
                oracle.add(k)
            }
            if (!inserted) { oracle.add(sixth) }
            if (!iterAscT(tm, oracle)) { ok = false }
            if (!cloneBidirT(tm)) { ok = false }
            let tail = ArrayList<Int64>(oracle)
            for (i in 0..tail.size / 2) {
                let tmp = tail.get(i).getOrThrow()
                tail[i] = tail.get(tail.size - 1 - i).getOrThrow()
                tail[tail.size - 1 - i] = tmp
            }
            if (!iterDescT(tm, tail.get(0).getOrThrow(), tail)) { ok = false }
        }
        @Expect(ok, true)
    }

    @TestCase
    func int64ExtremesSplit(): Unit {
        var ok = true
        let tm = TreeMap<Int64, Int64>()
        let extremes: ArrayList<Int64> = ArrayList<Int64>()
        extremes.add(Int64.Min)
        extremes.add(Int64.Min + 1)
        extremes.add(-1)
        extremes.add(0)
        extremes.add(1)
        extremes.add(Int64.Max - 1)
        extremes.add(Int64.Max)
        for (i in 0..7) { tm.add(extremes.get(6 - i).getOrThrow(), i) }
        var i12 = 0
        for (kv in tm) {
            if (kv[0] != extremes.get(i12).getOrThrow() || kv[1] != 6 - i12) { ok = false }
            i12 += 1
        }
        @Expect(i12, 7)
        @Expect(tm.first.getOrThrow()[0], Int64.Min)
        @Expect(tm.last.getOrThrow()[0], Int64.Max)
        let desc = ArrayList<Int64>()
        for (i in 0..7) { desc.add(extremes.get(6 - i).getOrThrow()) }
        var j12 = 0
        for (kv in tm.backward(Int64.Max, inclusive: true)) {
            if (kv[0] != desc.get(j12).getOrThrow()) { ok = false }
            j12 += 1
        }
        @Expect(j12, 7)
        let cp = tm.clone()
        @Expect(cp.size, 7)
        @Expect(ok, true)
    }

    @TestCase
    func clearReuseAfterMerges(): Unit {
        var ok = true
        let tm = TreeMap<Int64, Int64>()
        for (k in 0..200) { tm.add(200 - k, (200 - k) * 3) }
        for (k in 0..150) {
            let _ = tm.remove(k * 1 + 1)
        }
        tm.clear()
        @Expect(tm.size, 0)
        @Expect(tm.first.isSome(), false)
        var cnt = 0
        for (_ in tm) { cnt += 1 }
        @Expect(cnt, 0)
        for (k in 1..51) { tm.add(k, k * 3) }
        @Expect(iterAscT(tm, sortedRangeT(1, 50)), true)
        @Expect(ok, true)
    }

    @TestCase
    func alternatingDrain(): Unit {
        var ok = true
        let tm = TreeMap<Int64, Int64>()
        for (k in 0..64) { tm.add(64 - k, (64 - k) * 3) }
        var lo: Int64 = 1
        var hi: Int64 = 64
        for (step in 0..64) {
            if ((step % 2) == 0) {
                if (tm.removeFirst().getOrThrow()[0] != lo) { ok = false }
                lo += 1
            } else {
                if (tm.removeLast().getOrThrow()[0] != hi) { ok = false }
                hi -= 1
            }
            if (step % 8 == 0 && tm.size > 0) {
                if (tm.first.getOrThrow()[0] != lo || tm.last.getOrThrow()[0] != hi) { ok = false }
            }
        }
        @Expect(tm.size, 0)
        @Expect(ok, true)
    }

    @TestCase
    func viewsAfterMerges(): Unit {
        var ok = true
        let tm = TreeMap<Int64, Int64>()
        for (k in 0..128) { tm.add(k, k * 3) }
        for (k in 0..128) {
            if (k % 3 == 0) {
                let _ = tm.remove(k)
            }
        }
        var kc = 0
        var prevk: ?Int64 = None
        for (k in tm.keys()) {
            if (let Some(p) <- prevk) {
                if (k <= p) { ok = false }
            }
            prevk = Some(k)
            if (k % 3 == 0) { ok = false }
            kc += 1
        }
        @Expect(kc, 85)
        var vc = 0
        for (v in tm.values()) {
            if (v % 3 != 0) { ok = false }
            vc += 1
        }
        @Expect(vc, 85)
        @Expect(ok, true)
    }

    @TestCase
    func smallDomainChurn2000(): Unit {
        var ok = true
        let tm = TreeMap<Int64, Int64>()
        let rng = RngT(666)
        for (_ in 0..2000) {
            let op = rng.below(3)
            let k = rng.below(41)
            if (op == 0) {
                tm.add(k, k * 3)
            } else if (op == 1) {
                let _ = tm.remove(k)
            } else {
                let g = tm.get(k)
                if (g.isSome() && g.getOrThrow() != k * 3) { ok = false }
            }
            var iterCnt = 0
            for (_kv in tm) { iterCnt += 1 }
            if (tm.size != iterCnt) { ok = false }
        }
        let oracle = ArrayList<Int64>()
        for (k in 0..41) {
            if (tm.get(k).isSome()) { oracle.add(k) }
        }
        @Expect(iterAscT(tm, oracle), true)
        @Expect(cloneBidirT(tm), true)
        @Expect(ok, true)
    }
}
