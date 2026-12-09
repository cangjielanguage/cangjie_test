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

func chaosCmpAp(a: Int64, b: Int64): Ordering {
    if ((a * 7 + b * 13) % 3 == 0) { return Ordering.EQ }
    if ((a + b) % 2 == 0) { return Ordering.LT }
    return Ordering.GT
}

class FloodKeyAp <: Hashable & Equatable<FloodKeyAp> {
    let v: Int64
    init(v: Int64) { this.v = v }
    public func hashCode(): Int64 { 7 }
    public operator func ==(that: FloodKeyAp): Bool { this.v == that.v }
}

class EqDiffHashAp <: Hashable & Equatable<EqDiffHashAp> {
    let grp: Int64
    let idx: Int64
    init(grp: Int64, idx: Int64) { this.grp = grp; this.idx = idx }
    public func hashCode(): Int64 { grp * 10000 + idx }
    public operator func ==(that: EqDiffHashAp): Bool { this.grp == that.grp }
}

class MKeyAp <: Hashable & Equatable<MKeyAp> {
    public var v: Int64
    init(v: Int64) { this.v = v }
    public func hashCode(): Int64 { v }
    public operator func ==(that: MKeyAp): Bool { this.v == that.v }
}

func isPermutationOfAp(res: ArrayList<Int64>, n: Int64): Bool {
    if (res.size != n) { return false }
    let seen = HashSet<Int64>()
    for (x in res) { seen.add(x) }
    return seen.size == n
}

@Test
class TestAdversarialParity {
    @TestCase
    func chaosComparatorStableSortContractClean(): Unit {
        let a = ArrayList<Int64>()
        for (i in 0..256) { a.add(i) }
        var outcome = "NO-THROW"
        var perm = true
        try {
            a.sortBy(stable: true, comparator: chaosCmpAp)
        } catch (e: IndexOutOfBoundsException) {
            outcome = "IOOBE ${e}"
        } catch (e: Exception) {
            outcome = "${e}"
        }
        perm = isPermutationOfAp(a, 256)
        @Assert(outcome == "NO-THROW" || outcome.contains("IllegalArgumentException"))
    }

    @TestCase
    func chaosComparatorSmallNHealthy(): Unit {
        let a = ArrayList<Int64>()
        for (i in 0..64) { a.add(i) }
        var threw = false
        try {
            a.sortBy(stable: true, comparator: chaosCmpAp)
        } catch (e: Exception) {
            threw = true
        }
        @Assert(!threw)
        @Assert(isPermutationOfAp(a, 64))
    }

    @TestCase
    func chaosComparatorUnstableHealthy(): Unit {
        let a = ArrayList<Int64>()
        for (i in 0..256) { a.add(i) }
        var threw = false
        try {
            a.sortBy(stable: false, comparator: chaosCmpAp)
        } catch (e: Exception) {
            threw = true
        }
        @Assert(!threw)
        @Assert(isPermutationOfAp(a, 256))
    }

    @TestCase
    func hashFloodCorrectAndOrderDeterministic(): Unit {
        let m = HashMap<FloodKeyAp, Int64>()
        for (i in 0..4096) { m.add(FloodKeyAp(i), i) }
        var ok = m.size == 4096
        if (m.get(FloodKeyAp(0)).getOrThrow() != 0) { ok = false }
        if (m.get(FloodKeyAp(4095)).getOrThrow() != 4095) { ok = false }
        var s: Int64 = 0
        var c: Int64 = 0
        for (kv in m) { s += kv[1]; c += 1 }
        if (s != 4096 * 4095 / 2 || c != 4096) { ok = false }
        @Assert(ok)
        let oA = ArrayList<Int64>()
        let m2 = HashMap<FloodKeyAp, Int64>()
        for (i in 0..1024) { m2.add(FloodKeyAp(i), i) }
        for (kv in m2) { oA.add(kv[1]) }
        let oB = ArrayList<Int64>()
        let m3 = HashMap<FloodKeyAp, Int64>()
        for (i in 0..1024) { m3.add(FloodKeyAp(i), i) }
        for (kv in m3) { oB.add(kv[1]) }
        var same = oA.size == 1024 && oB.size == 1024
        if (same) {
            for (i in 0..1024) { if (oA[i] != oB[i]) { same = false } }
        }
        @Assert(same)
    }

    @TestCase
    func eqHashDiffScatterJavaParity(): Unit {
        let m = HashMap<EqDiffHashAp, Int64>()
        for (g in 0..10) {
            for (i in 0..10) { m.add(EqDiffHashAp(g, i), g * 10 + i) }
        }
        @Assert(m.size == 100)
        let exact = m.get(EqDiffHashAp(3, 7))
        @Assert(exact.isSome())
        let fresh = m.get(EqDiffHashAp(3, 9999))
        @Assert(fresh.isNone())
    }

    @TestCase
    func mutableKeyStrandedJavaParity(): Unit {
        let k = MKeyAp(5)
        let m = HashMap<MKeyAp, Int64>()
        m.add(k, 100)
        k.v = 6
        @Assert(m.size == 1)
        @Assert(m.get(k).isNone())
        @Assert(m.get(MKeyAp(5)).isNone())
    }
}
