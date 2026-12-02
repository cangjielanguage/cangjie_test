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

class Boom <: Exception {
    public init() {
        super("boom")
    }
}

var gCalls = 0
var gThrowAt = 0

class CmpKey <: Comparable<CmpKey> {
    let v: Int64
    init(v: Int64) {
        this.v = v
    }
    public func compare(other: CmpKey): Ordering {
        gCalls += 1
        if (gThrowAt > 0 && gCalls >= gThrowAt) { throw Boom() }
        if (this.v < other.v) { return Ordering.LT }
        if (this.v > other.v) { return Ordering.GT }
        return Ordering.EQ
    }
}

func buildTm(n: Int64): TreeMap<CmpKey, Int64> {
    let m = TreeMap<CmpKey, Int64>()
    for (i in 0..n) {
        m.add(CmpKey(i), i * 10)
    }
    return m
}

func buildTs(n: Int64): TreeSet<CmpKey> {
    let s = TreeSet<CmpKey>()
    for (i in 0..n) {
        s.add(CmpKey(i))
    }
    return s
}

func oracleOf(from: Int64, to: Int64): ArrayList<Int64> {
    let o = ArrayList<Int64>()
    for (i in from..to) { o.add(i) }
    return o
}

func tmInvariant(m: TreeMap<CmpKey, Int64>, oracle: ArrayList<Int64>): Bool {
    gThrowAt = 0
    gCalls = 0
    if (m.size != oracle.size) { return false }
    var c = 0
    let it = m.iterator()
    try {
        while (c <= oracle.size) {
            let n = it.next()
            if (n.isNone()) { break }
            let kv = n.getOrThrow()
            let k = kv[0].v
            if (c >= oracle.size) { return false }
            if (k != oracle[c]) { return false }
            if (kv[1] != oracle[c] * 10) { return false }
            c += 1
        }
    } catch (e: Exception) {
        return false
    }
    if (c != oracle.size) { return false }
    for (k in oracle) {
        let g = m.get(CmpKey(k))
        if (g.isNone() || g.getOrThrow() != k * 10) { return false }
    }
    if (oracle.size > 0) {
        if (m.first.getOrThrow()[0].v != oracle[0]) { return false }
        if (m.last.getOrThrow()[0].v != oracle[oracle.size - 1]) { return false }
    }
    return true
}

func tsInvariant(s: TreeSet<CmpKey>, oracle: ArrayList<Int64>): Bool {
    gThrowAt = 0
    gCalls = 0
    if (s.size != oracle.size) { return false }
    var c = 0
    let it = s.iterator()
    try {
        while (c <= oracle.size) {
            let n = it.next()
            if (n.isNone()) { break }
            if (c >= oracle.size) { return false }
            if (n.getOrThrow().v != oracle[c]) { return false }
            c += 1
        }
    } catch (e: Exception) {
        return false
    }
    if (c != oracle.size) { return false }
    for (k in oracle) {
        if (!s.contains(CmpKey(k))) { return false }
    }
    return true
}

const N: Int64 = 15
const PMAX: Int64 = 31

@Test
class TestTreeCmpThrowSweep {
    @TestCase
    func treeMapPutThrowSweepTreeInvariant(): Unit {
        for (nk in [-1, 7, 100]) {
            for (p in 1..PMAX + 1) {
                let m = buildTm(N)
                let oracle = oracleOf(0, N)
                gCalls = 0
                gThrowAt = p
                var threw = false
                try {
                    m.add(CmpKey(nk), nk * 10)
                } catch (e: Exception) {
                    threw = true
                }
                if (threw) {
                    @Expect(tmInvariant(m, oracle), true)
                    m.add(CmpKey(1000), 10000)
                    oracle.add(1000)
                    @Expect(tmInvariant(m, oracle), true)
                } else {
                    if (nk != 7) {
                        let at = if (nk < 0) { 0 } else if (nk > N - 1) { oracle.size } else { nk }
                        oracle.add(nk, at: at)
                    }
                    @Expect(tmInvariant(m, oracle), true)
                }
            }
        }
    }

    @TestCase
    func treeMapRemoveThrowSweepTreeInvariant(): Unit {
        for (dk in [0, 7, 14]) {
            for (p in 1..PMAX + 1) {
                let m = buildTm(N)
                let oracle = oracleOf(0, N)
                gCalls = 0
                gThrowAt = p
                var threw = false
                try {
                    let _ = m.remove(CmpKey(dk))
                } catch (e: Exception) {
                    threw = true
                }
                if (threw) {
                    @Expect(tmInvariant(m, oracle), true)
                } else {
                    var oi = -1
                    for (i in 0..oracle.size) {
                        if (oracle[i] == dk) { oi = i }
                    }
                    let _ = oracle.remove(at: oi)
                    @Expect(tmInvariant(m, oracle), true)
                }
            }
        }
    }

    @TestCase
    func treeMapReadonlyThrowSweepTreeInvariant(): Unit {
        for (p in 1..PMAX + 1) {
            let m = buildTm(N)
            let oracle = oracleOf(0, N)
            gCalls = 0
            gThrowAt = p
            try { let _ = m.get(CmpKey(7)) } catch (e: Exception) { }
            try { let _ = m.first } catch (e: Exception) { }
            try { let _ = m.last } catch (e: Exception) { }
            try {
                let it = m.forward(CmpKey(7), inclusive: false)
                let _ = it.next()
            } catch (e: Exception) { }
            @Expect(tmInvariant(m, oracle), true)
        }
    }

    @TestCase
    func treeMapPutSweepThenFullDrain(): Unit {
        let m2 = buildTm(N)
        let oracle2 = oracleOf(0, N)
        for (p in 1..PMAX + 1) {
            gCalls = 0
            gThrowAt = p
            var threw = false
            try { m2.add(CmpKey(100 + p), (100 + p) * 10) } catch (e: Exception) { threw = true }
            if (!threw) {
                var oi = 0
                while (oi < oracle2.size && oracle2[oi] < 100 + p) { oi += 1 }
                oracle2.add(100 + p, at: oi)
            }
        }
        gThrowAt = 0
        @Expect(tmInvariant(m2, oracle2), true)
        while (oracle2.size > 0) {
            let k = oracle2[0]
            let removed = m2.remove(CmpKey(k))
            @Expect(removed.getOrThrow(), k * 10)
            let _ = oracle2.remove(at: 0)
            @Expect(tmInvariant(m2, oracle2), true)
        }
    }

    @TestCase
    func treeSetPutRemoveThrowSweepTreeInvariant(): Unit {
        for (p in 1..PMAX + 1) {
            let s = buildTs(N)
            let oracle = oracleOf(0, N)
            gCalls = 0
            gThrowAt = p
            var threw = false
            try { s.add(CmpKey(20)) } catch (e: Exception) { threw = true }
            if (threw) {
                @Expect(tsInvariant(s, oracle), true)
            } else {
                oracle.add(20)
                @Expect(tsInvariant(s, oracle), true)
            }
            let s2 = buildTs(N)
            let oracle2 = oracleOf(0, N)
            gCalls = 0
            gThrowAt = p
            var threw2 = false
            try { let _ = s2.remove(CmpKey(7)) } catch (e: Exception) { threw2 = true }
            if (threw2) {
                @Expect(tsInvariant(s2, oracle2), true)
            } else {
                var oi = -1
                for (i in 0..oracle2.size) {
                    if (oracle2[i] == 7) { oi = i }
                }
                let _ = oracle2.remove(at: oi)
                @Expect(tsInvariant(s2, oracle2), true)
            }
        }
    }
}
