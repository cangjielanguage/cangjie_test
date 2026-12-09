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

class MutKeyC <: Hashable & Equatable<MutKeyC> {
    var v: Int64 = 0
    var hc: Int64 = 0
    init(v: Int64) {
        this.v = v
        this.hc = v
    }
    public func hashCode(): Int64 {
        return this.hc
    }
    public operator func ==(that: MutKeyC): Bool {
        return this.v == that.v
    }
}

func listsEqC(a: ArrayList<Int64>, b: ArrayList<Int64>): Bool {
    if (a.size != b.size) { return false }
    for (i in 0..a.size) {
        if (a[i] != b[i]) { return false }
    }
    return true
}

@Test
class TestCpythonCorpus {
    @TestCase
    func dictBoolLenContains(): Unit {
        let d = HashMap<Int64, Int64>()
        @Expect(d.size, 0)
        @Expect(d.contains(1), false)
        for (k in 1..13) { d.add(k, k * 10) }
        @Expect(d.size, 12)
        @Expect(d.contains(5), true)
        @Expect(d.contains(99), false)
    }

    @TestCase
    func dictPopContract(): Unit {
        let d = HashMap<Int64, Int64>()
        d.add(7, 70)
        @Expect(d.remove(7).getOrThrow(), 70)
        @Expect(d.remove(7).isNone(), true)
    }

    @TestCase
    func dictResize1(): Unit {
        let d = HashMap<Int64, Int64>()
        for (k in 1..31) { d.add(k, k) }
        for (k in 1..31) { let _ = d.remove(k) }
        for (k in 100..104) { d.add(k, k) }
        @Expect(d.size, 4)
        for (kv in d) {
            @Expect(kv[0] >= 100 && kv[0] <= 103, true)
            @Expect(kv[1], kv[0])
        }
    }

    @TestCase
    func dictResize2Churn(): Unit {
        let d = HashMap<Int64, Int64>()
        for (cyc in 0..6) {
            for (k in 1..41) { d.add(cyc * 100 + k, k) }
            for (k in 1..41) {
                if (k % 2 == 0) { let _ = d.remove(cyc * 100 + k) }
            }
        }
        @Expect(d.size, 120)
        var ok = true
        for (cyc in 0..6) {
            for (k in 1..41) {
                if (k % 2 == 1) {
                    let g = d.get(cyc * 100 + k)
                    if (g.isNone() || g.getOrThrow() != k) { ok = false }
                }
            }
        }
        @Assert(ok)
    }

    @TestCase
    func dictCopyFuzz(): Unit {
        var ok = true
        for (n in 0..31) {
            let src = HashMap<Int64, Int64>()
            for (k in 1..n + 1) { src.add(k, k * 3) }
            for (k in 1..n + 1) {
                if (k % 4 == 0) { let _ = src.remove(k) }
            }
            let cp = src.clone()
            if (cp.size != src.size) { ok = false }
            for (kv in src) {
                let g = cp.get(kv[0])
                if (g.isNone() || g.getOrThrow() != kv[1]) { ok = false }
            }
            for (kv in cp) {
                let g = src.get(kv[0])
                if (g.isNone() || g.getOrThrow() != kv[1]) { ok = false }
            }
        }
        @Assert(ok)
    }

    @TestCase
    func dictSetitemAtomicAtResize(): Unit {
        let d = HashMap<Int64, Int64>()
        for (k in 1..13) { d.add(k, k) }
        for (k in 1..13) { d.add(k, k * 5) }
        @Expect(d.size, 12)
        var ok = true
        for (k in 1..13) {
            let g = d.get(k)
            if (g.isNone() || g.getOrThrow() != k * 5) { ok = false }
        }
        @Assert(ok)
    }

    @TestCase
    func dictMutatingIterationDeleteRaises(): Unit {
        let d = HashMap<Int64, Int64>()
        for (k in 1..11) { d.add(k, k) }
        var threw = false
        try {
            for (kv in d) {
                let _ = d.remove(kv[0])
            }
        } catch (e: Exception) {
            threw = true
        }
        @Assert(threw)
    }

    @TestCase
    func dictEqInsertionOrderInsensitive(): Unit {
        let da = HashMap<Int64, Int64>()
        let db = HashMap<Int64, Int64>()
        for (k in 1..11) {
            da.add(k, k)
            db.add(11 - k, 11 - k)
        }
        @Assert(da == db)
        @Assert(da != HashMap<Int64, Int64>())
    }

    @TestCase
    func dictClearReuse(): Unit {
        let d = HashMap<Int64, Int64>()
        for (k in 1..41) { d.add(k, k) }
        d.clear()
        d.add(1, 1)
        @Expect(d.size, 1)
        @Expect(d.get(1).getOrThrow(), 1)
    }

    @TestCase
    func setUniquification(): Unit {
        let s = HashSet<Int64>()
        let src = ArrayList<Int64>([1, 2, 2, 3, 3, 3, 1, 4])
        s.add(all: src)
        @Expect(s.size, 4)
        @Expect(s.contains(1), true)
        @Expect(s.contains(4), true)
    }

    @TestCase
    func setAddDiscardContract(): Unit {
        let s = HashSet<Int64>()
        @Expect(s.add(5), true)
        @Expect(s.add(5), false)
        @Expect(s.remove(5), true)
        @Expect(s.remove(5), false)
        @Expect(s.size, 0)
    }

    @TestCase
    func setCopyIndependence(): Unit {
        let s = HashSet<Int64>()
        for (k in 1..21) { s.add(k) }
        let c = s.clone()
        let _ = c.remove(1)
        @Expect(s.size, 20)
        @Expect(c.size, 19)
    }

    @TestCase
    func setDoNotRehashKeysStranding(): Unit {
        let s = HashSet<MutKeyC>()
        let mk = MutKeyC(7)
        let _ = s.add(mk)
        mk.hc = 999
        @Expect(s.contains(mk), false)
        var iterateSees = false
        for (x in s) {
            if (x.v == 7) { iterateSees = true }
        }
        @Assert(iterateSees)
        @Expect(s.remove(mk), false)
        @Expect(s.size, 1)
    }

    @TestCase
    func listBasicAppendInsertPop(): Unit {
        let l = ArrayList<Int64>()
        for (i in 0..5) { l.add(i) }
        l.add(99, at: 2)
        @Expect(l.size, 6)
        let popped = l.remove(at: 2)
        @Expect(popped, 99)
        @Expect(l.size, 5)
        @Expect(l[0], 0)
        @Expect(l[4], 4)
    }

    @TestCase
    func listTruthLen(): Unit {
        let l = ArrayList<Int64>()
        @Expect(l.size, 0)
        l.add(1)
        @Expect(l.size, 1)
    }

    @TestCase
    func listInsertBounds(): Unit {
        let l = ArrayList<Int64>([1, 2, 3])
        l.add(4, at: 3)
        @Expect(l.size, 4)
        @Expect(l[3], 4)
        var threw = false
        try {
            l.add(5, at: 9)
        } catch (e: Exception) {
            threw = true
        }
        @Assert(threw)
    }

    @TestCase
    func listPopEmptyRaises(): Unit {
        let l = ArrayList<Int64>()
        var threw = false
        try {
            let _ = l.remove(at: 0)
        } catch (e: Exception) {
            threw = true
        }
        @Assert(threw)
    }

    @TestCase
    func listCountIndexRemoveInterplay(): Unit {
        let l = ArrayList<Int64>()
        for (i in 0..500) { l.add(i % 10) }
        var cnt = 0
        for (v in l) {
            if (v == 7) { cnt += 1 }
        }
        @Expect(cnt, 50)
        while (l.contains(7)) {
            for (i in 0..l.size) {
                if (l[i] == 7) {
                    let _ = l.remove(at: i)
                    break
                }
            }
        }
        @Expect(l.size, 450)
        @Expect(l.contains(7), false)
    }

    @TestCase
    func listSortReverseExact(): Unit {
        let l = ArrayList<Int64>([3, 1, 2])
        l.sort()
        l.reverse()
        @Expect(l[0], 3)
        @Expect(l[1], 2)
        @Expect(l[2], 1)
    }

    @TestCase
    func dequeRoundRobinExact(): Unit {
        let dq = ArrayDeque<Int64>()
        for (i in 1..7) { dq.addLast(i) }
        let _ = dq.removeFirst()
        let _ = dq.removeLast()
        dq.addFirst(0)
        dq.addLast(6)
        @Expect(dq.size, 6)
        let arr = ArrayList<Int64>()
        for (v in dq) { arr.add(v) }
        let exp = ArrayList<Int64>([0, 2, 3, 4, 5, 6])
        @Assert(listsEqC(arr, exp))
    }

    @TestCase
    func arrayQueueFifoExact(): Unit {
        let q = ArrayQueue<Int64>()
        for (i in 1..6) { q.add(i) }
        let _ = q.remove()
        q.add(6)
        @Expect(q.size, 5)
        let arr = ArrayList<Int64>()
        for (v in q) { arr.add(v) }
        let exp = ArrayList<Int64>([2, 3, 4, 5, 6])
        @Assert(listsEqC(arr, exp))
    }
}
