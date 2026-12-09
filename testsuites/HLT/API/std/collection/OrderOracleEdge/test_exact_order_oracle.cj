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

func listsEqO(a: ArrayList<Int64>, b: ArrayList<Int64>): Bool {
    if (a.size != b.size) { return false }
    for (i in 0..a.size) {
        if (a[i] != b[i]) { return false }
    }
    return true
}

class RngO {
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
        return this.next() % bound
    }
}

class HModelO {
    let keys: ArrayList<Int64>
    let vals: ArrayList<Int64>
    let dead: ArrayList<Bool>
    let free: ArrayList<Int64>
    init() {
        this.keys = ArrayList<Int64>()
        this.vals = ArrayList<Int64>()
        this.dead = ArrayList<Bool>()
        this.free = ArrayList<Int64>()
    }
    func liveKeys(): ArrayList<Int64> {
        let out = ArrayList<Int64>()
        for (i in 0..keys.size) {
            if (!dead[i]) { out.add(keys[i]) }
        }
        return out
    }
    func size(): Int64 {
        var n = 0
        for (i in 0..dead.size) {
            if (!dead[i]) { n += 1 }
        }
        return n
    }
    func findLive(k: Int64): Int64 {
        for (i in 0..keys.size) {
            if (!dead[i] && keys[i] == k) { return i }
        }
        return -1
    }
    func add(k: Int64, v: Int64): Unit {
        let ei = findLive(k)
        if (ei >= 0) {
            vals[ei] = v
            return
        }
        var slot = -1
        if (free.size > 0) {
            slot = free[free.size - 1]
        }
        if (slot >= 0) {
            keys[slot] = k
            vals[slot] = v
            dead[slot] = false
            let _ = free.remove(at: free.size - 1)
        } else {
            keys.add(k)
            vals.add(v)
            dead.add(false)
        }
    }
    func remove(k: Int64): Bool {
        let ei = findLive(k)
        if (ei < 0) { return false }
        dead[ei] = true
        free.add(ei)
        return true
    }
    func get(k: Int64): Option<Int64> {
        let ei = findLive(k)
        if (ei < 0) { return None }
        return Some(vals[ei])
    }
    func reserve(n: Int64): Unit {
        if (n < size()) { return }
    }
}

func runExactOrderDiff(seed: Int64): Bool {
    let rng = RngO(seed * 7919 + 101)
    let hm = HashMap<Int64, Int64>()
    hm.reserve(64)
    let model = HModelO()
    var counter: Int64 = 1
    let removedPool = ArrayList<Int64>()
    for (i in 0..8) {
        hm.add(counter, counter * 7 + 1)
        model.add(counter, counter * 7 + 1)
        counter += 1
    }
    for (op in 0..250) {
        let live = model.liveKeys()
        let liveSize = live.size
        let r = rng.below(100)
        if (liveSize > 36 || (r < 30 && liveSize >= 1)) {
            let vic = live[rng.below(liveSize)]
            let rr = hm.remove(vic)
            let mr = model.remove(vic)
            if (rr.isNone() != !mr) { return false }
            removedPool.add(vic)
        } else if (r < 45 || liveSize < 3) {
            hm.add(counter, counter * 7 + 1)
            model.add(counter, counter * 7 + 1)
            counter += 1
        } else if (r < 55 && removedPool.size > 0) {
            let idx = rng.below(removedPool.size)
            let k = removedPool[idx]
            if (model.findLive(k) < 0) {
                hm.add(k, k * 7 + 1)
                model.add(k, k * 7 + 1)
            }
        } else if (r < 65) {
            let vic = live[rng.below(liveSize)]
            let nv = vic * 3 + 5
            hm.add(vic, nv)
            model.add(vic, nv)
        } else if (r < 75) {
            let probe = rng.below(counter + 5)
            let gReal = hm.get(probe)
            let gModel = model.get(probe)
            if (gReal.isNone() != gModel.isNone()) { return false }
            if (gReal.isSome() && gReal.getOrThrow() != gModel.getOrThrow()) { return false }
        } else if (r < 85) {
            let oReal = ArrayList<Int64>()
            for (kv in hm) { oReal.add(kv[0]) }
            if (!listsEqO(oReal, model.liveKeys())) { return false }
        } else if (r < 93) {
            let n = rng.below(31) + 30
            hm.reserve(n)
            model.reserve(n)
        } else {
            let probe = rng.below(counter + 5)
            if (hm.contains(probe) != (model.findLive(probe) >= 0)) { return false }
        }
        if (hm.size != model.size()) { return false }
        let oFinal = ArrayList<Int64>()
        for (kv in hm) { oFinal.add(kv[0]) }
        if (!listsEqO(oFinal, model.liveKeys())) { return false }
    }
    return true
}

struct BigSO {
    let a: Int64
    let b: Int64
    let c: Int64
    let d: Int64
    let e: Int64
    let f: Int64
    let g: Int64
    let h: Int64
    init(v: Int64) {
        a = v
        b = v + 1
        c = v + 2
        d = v + 3
        e = v + 4
        f = v + 5
        g = v + 6
        h = v + 7
    }
    func fieldsOk(v: Int64): Bool {
        return a == v && b == v + 1 && c == v + 2 && d == v + 3 && e == v + 4 && f == v + 5 && g == v + 6 && h == v + 7
    }
}

@Test
class TestExactOrderOracle {
    @TestCase
    func freeSlotStackLifoRemoveDescAddNew(): Unit {
        let m = HashMap<Int64, Int64>()
        for (k in 1..41) { m.add(k, k) }
        let _ = m.remove(40)
        let _ = m.remove(2)
        m.add(100, 100)
        let order = ArrayList<Int64>()
        for (kv in m) { order.add(kv[0]) }
        let expected = ArrayList<Int64>()
        expected.add(1)
        expected.add(100)
        for (k in 3..40) { expected.add(k) }
        @Assert(listsEqO(order, expected))
    }

    @TestCase
    func readdRemovedKeyTakesLastFreedSlot(): Unit {
        let m = HashMap<Int64, Int64>()
        for (k in 1..11) { m.add(k, k) }
        let _ = m.remove(3)
        let _ = m.remove(7)
        m.add(3, 30)
        let order = ArrayList<Int64>()
        for (kv in m) { order.add(kv[0]) }
        let expected = ArrayList<Int64>([1, 2, 4, 5, 6, 3, 8, 9, 10])
        @Assert(listsEqO(order, expected))
    }

    @TestCase
    func readdRemovedKeyLifoOwnSlotWhenPushedLast(): Unit {
        let m = HashMap<Int64, Int64>()
        for (k in 1..11) { m.add(k, k) }
        let _ = m.remove(7)
        let _ = m.remove(3)
        m.add(3, 30)
        let order = ArrayList<Int64>()
        for (kv in m) { order.add(kv[0]) }
        let expected = ArrayList<Int64>([1, 2, 3, 4, 5, 6, 8, 9, 10])
        @Assert(listsEqO(order, expected))
    }

    @TestCase
    func reserveKeepsTombstoneHolesLifo(): Unit {
        let m = HashMap<Int64, Int64>()
        for (k in 1..11) { m.add(k, k) }
        let _ = m.remove(2)
        let _ = m.remove(4)
        m.reserve(64)
        m.add(100, 100)
        let order = ArrayList<Int64>()
        for (kv in m) { order.add(kv[0]) }
        let expected = ArrayList<Int64>([1, 3, 100, 5, 6, 7, 8, 9, 10])
        @Assert(listsEqO(order, expected))
    }

    @TestCase
    func exactOrderDifferentialStackLifo21Seeds(): Unit {
        var bad = 0
        for (seed in 1..22) {
            if (!runExactOrderDiff(seed)) { bad += 1 }
        }
        @Expect(bad, 0)
    }

    @TestCase
    func bigStructResizeHolefillExact(): Unit {
        let big = HashMap<Int64, BigSO>()
        for (k in 1..51) { big.add(k, BigSO(k)) }
        var ok = big.size == 50
        for (k in 1..51) {
            let g = big.get(k)
            if (g.isNone() || !g.getOrThrow().fieldsOk(k)) { ok = false }
        }
        for (k in 1..51) {
            if (k % 2 == 0) { let _ = big.remove(k) }
        }
        big.reserve(100)
        for (k in 1..51) {
            if (k % 2 == 1) {
                let g = big.get(k)
                if (g.isNone() || !g.getOrThrow().fieldsOk(k)) { ok = false }
            } else if (big.get(k).isSome()) { ok = false }
        }
        for (n in 100..125) { big.add(n, BigSO(n)) }
        for (k in 1..51) {
            if (k % 2 == 1) {
                let g = big.get(k)
                if (g.isNone() || !g.getOrThrow().fieldsOk(k)) { ok = false }
            }
        }
        for (n in 100..125) {
            let g = big.get(n)
            if (g.isNone() || !g.getOrThrow().fieldsOk(n)) { ok = false }
        }
        @Assert(ok)
        @Expect(big.size, 50)
    }

    @TestCase
    func bigStructCloneFieldExact(): Unit {
        let big = HashMap<Int64, BigSO>()
        for (k in 1..51) { big.add(k, BigSO(k)) }
        for (k in 1..51) {
            if (k % 2 == 0) { let _ = big.remove(k) }
        }
        big.reserve(100)
        for (n in 100..125) { big.add(n, BigSO(n)) }
        let c = big.clone()
        var ok = c.size == 50
        for (kv in c) {
            let g = c.get(kv[0])
            if (g.isNone() || !g.getOrThrow().fieldsOk(kv[0])) { ok = false }
        }
        @Assert(ok)
    }

    @TestCase
    func bigStructChurnFieldExact(): Unit {
        let rng = RngO(424242)
        let m = HashMap<Int64, BigSO>()
        var cu: Int64 = 1
        var ok = true
        for (op in 0..300) {
            let r = rng.below(100)
            if (r < 50 || m.size < 3) {
                m.add(cu, BigSO(cu))
                cu += 1
            } else {
                let vic = rng.below(cu) + 1
                let _ = m.remove(vic)
            }
            if (op % 10 == 9) {
                for (kv in m) {
                    let g = m.get(kv[0])
                    if (g.isNone() || !g.getOrThrow().fieldsOk(kv[0])) { ok = false }
                }
            }
        }
        @Assert(ok)
    }

    @TestCase
    func bigStructArrayListShiftExact(): Unit {
        let al = ArrayList<BigSO>()
        for (i in 0..60) { al.add(BigSO(i)) }
        for (i in 0..30) {
            let _ = al.remove(at: 0)
        }
        for (i in 0..20) { al.add(BigSO(1000 + i)) }
        var ok = al.size == 50
        for (idx in 0..al.size) {
            let s = al[idx]
            let want = if (idx < al.size - 20) { 30 + idx } else { 1000 + idx - (al.size - 20) }
            if (!s.fieldsOk(want)) { ok = false }
        }
        @Assert(ok)
    }
}
