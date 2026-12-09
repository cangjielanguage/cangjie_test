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

class EcmaRng {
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
    func inRange(lo: Int64, hi: Int64): Int64 {
        return lo + this.below(hi - lo + 1)
    }
}

func clampI(v: Int64, lo: Int64, hi: Int64): Int64 {
    if (v < lo) { return lo }
    if (v > hi) { return hi }
    return v
}

func spliceOracle(arr: ArrayList<Int64>, start: Int64, dc: Int64, items: ArrayList<Int64>): (ArrayList<Int64>, ArrayList<Int64>) {
    let len = arr.size
    let s = if (start < 0) { clampI(len + start, 0, len) } else { clampI(start, 0, len) }
    let dc2 = clampI(dc, 0, len - s)
    let removed = ArrayList<Int64>()
    let rmHi = s + dc2
    for (i in s..rmHi) { removed.add(arr[i]) }
    let next = ArrayList<Int64>()
    for (i in 0..s) { next.add(arr[i]) }
    for (i in 0..items.size) { next.add(items[i]) }
    let tailLo = s + dc2
    for (i in tailLo..len) { next.add(arr[i]) }
    return (removed, next)
}

func listsEq64(a: ArrayList<Int64>, b: ArrayList<Int64>): Bool {
    if (a.size != b.size) { return false }
    for (i in 0..a.size) {
        if (a[i] != b[i]) { return false }
    }
    return true
}

func runSpliceDifferential(seed: Int64): Bool {
    let r = EcmaRng(seed * 7919 + 13)
    let real = ArrayList<Int64>()
    var model = ArrayList<Int64>()
    let initN = r.inRange(0, 40)
    for (i in 0..initN) {
        let v = r.inRange(0, 1000)
        real.add(v)
        model.add(v)
    }
    for (op in 0..200) {
        let start = r.inRange(-5, model.size + 5)
        let dc = r.inRange(-3, model.size + 3)
        let nItems = r.below(4)
        let items = ArrayList<Int64>()
        for (i in 0..nItems) { items.add(r.inRange(0, 1000)) }
        let (expRemoved, expNext) = spliceOracle(model, start, dc, items)
        let len = real.size
        let s = if (start < 0) { clampI(len + start, 0, len) } else { clampI(start, 0, len) }
        let dc2 = clampI(dc, 0, len - s)
        let e2 = s + dc2
        let rg = s..e2
        let gotRemoved = real.slice(rg)
        real.remove(rg)
        real.add(all: items, at: s)
        if (!listsEq64(real, expNext) || !listsEq64(gotRemoved, expRemoved)) {
            return false
        }
        model = expNext
    }
    return true
}

func buildScrambledStrings(): (ArrayList<String>, HashMap<String, Int64>) {
    let m = HashMap<String, Int64>()
    let ins = ArrayList<String>()
    for (i in 0..50) {
        let k = if (i % 3 == 0) { "z${49 - i}" } else if (i % 3 == 1) { "a${i * 7 % 50}" } else { "m${i * 13 % 50}" }
        if (!m.contains(k)) {
            m.add(k, i)
            ins.add(k)
        }
    }
    return (ins, m)
}

@Test
class TestEcmaSemantics {
    @TestCase
    func spliceDifferential31SeedsMatchOracle(): Unit {
        var bad = 0
        for (seed in 1..32) {
            if (!runSpliceDifferential(seed)) { bad += 1 }
        }
        @Expect(bad, 0)
    }

    @TestCase
    func hmIterationOrderIsInsertionOrder(): Unit {
        let (ins, m) = buildScrambledStrings()
        let order = ArrayList<String>()
        for (kv in m) { order.add(kv[0]) }
        var matched = order.size == ins.size
        for (i in 0..ins.size) {
            if (order[i] != ins[i]) { matched = false }
        }
        @Assert(matched)
    }

    @TestCase
    func hsIterationOrderIsInsertionOrder(): Unit {
        let s = HashSet<String>()
        let ins = ArrayList<String>()
        for (i in 0..40) {
            let k = if (i % 2 == 0) { "w${39 - i}" } else { "q${i * 11 % 40}" }
            if (!s.contains(k)) {
                s.add(k)
                ins.add(k)
            }
        }
        let order = ArrayList<String>()
        for (v in s) { order.add(v) }
        var matched = order.size == ins.size
        for (i in 0..ins.size) {
            if (order[i] != ins[i]) { matched = false }
        }
        @Assert(matched)
    }

    @TestCase
    func hmReaddExistingKeepsPosition(): Unit {
        let m = HashMap<String, Int64>()
        for (k in 1..11) { m.add("k${k}", k) }
        let _ = m.add("k3", 999)
        let order = ArrayList<String>()
        for (kv in m) { order.add(kv[0]) }
        var matched = order.size == 10
        for (i in 0..10) {
            if (order[i] != "k${i + 1}") { matched = false }
        }
        @Assert(matched)
        @Expect(m.get("k3").getOrThrow(), 999)
    }

    @TestCase
    func hmRemoveReaddKeepsOriginalSlot(): Unit {
        let m = HashMap<String, Int64>()
        for (k in 1..11) { m.add("k${k}", k) }
        let _ = m.remove("k3")
        let _ = m.add("k3", 3)
        let order = ArrayList<String>()
        for (kv in m) { order.add(kv[0]) }
        var matched = order.size == 10
        for (i in 0..10) {
            if (order[i] != "k${i + 1}") { matched = false }
        }
        @Assert(matched)
    }

    @TestCase
    func hmRemoveReaddKeepsSlotAfterResize(): Unit {
        let m = HashMap<String, Int64>()
        for (k in 1..41) { m.add("k${k}", k) }
        let _ = m.remove("k7")
        let _ = m.remove("k33")
        let _ = m.add("k33", 33)
        let _ = m.add("k7", 7)
        let order = ArrayList<String>()
        for (kv in m) { order.add(kv[0]) }
        var matched = order.size == 40
        for (i in 0..40) {
            if (order[i] != "k${i + 1}") { matched = false }
        }
        @Assert(matched)
    }

    @TestCase
    func hmResizeRelativeOrderPreserved(): Unit {
        let m = HashMap<Int64, Int64>()
        for (k in 1..13) { m.add(k, k) }
        let before = ArrayList<Int64>()
        for (kv in m) { before.add(kv[0]) }
        for (k in 13..25) { m.add(k, k) }
        let afterFirst12 = ArrayList<Int64>()
        for (kv in m) {
            if (kv[0] >= 1 && kv[0] <= 12) { afterFirst12.add(kv[0]) }
        }
        @Assert(listsEq64(before, afterFirst12))
    }
}
