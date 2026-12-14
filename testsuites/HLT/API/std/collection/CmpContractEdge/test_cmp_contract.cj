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

import std.sort.*
import std.collection.*
import std.unittest.*
import std.unittest.testmacro.*

class C {
    var v: Int64 = 0
    init(v: Int64) { this.v = v }
}

func cycCmp(a: C, b: C): Ordering {
    let d = (b.v - a.v + 3) % 3
    if (d == 1) { return Ordering.LT }
    if (d == 2) { return Ordering.GT }
    return Ordering.EQ
}

var callN: Int64 = 0
func traitorCmp(a: C, b: C): Ordering {
    callN += 1
    if (callN == 3 && ((a.v == 0 && b.v == 1) || (a.v == 1 && b.v == 0))) {
        return Ordering.GT
    }
    return a.v.compare(b.v)
}

var throwN: Int64 = 0
func lateThrowCmp(a: C, b: C): Ordering {
    throwN += 1
    if (throwN == 60) { throw IllegalStateException("cmp boom") }
    return a.v.compare(b.v)
}

class EqKey <: Comparable<EqKey> {
    let tag: Int64
    init(tag: Int64) { this.tag = tag }
    public func compare(that: EqKey): Ordering { return Ordering.EQ }
}

class AntiKey <: Comparable<AntiKey> {
    let tag: Int64
    init(tag: Int64) { this.tag = tag }
    public func compare(that: AntiKey): Ordering { return Ordering.GT }
}

class BadHashKey2 <: Hashable & Equatable<BadHashKey2> {
    static var seq: Int64 = 0
    let tag: Int64
    let salt: Int64
    init(tag: Int64) {
        this.tag = tag
        BadHashKey2.seq += 1
        this.salt = BadHashKey2.seq
    }
    public operator func ==(that: BadHashKey2): Bool {
        return this.tag == that.tag
    }
    public func hashCode(): Int64 {
        return this.salt * 31 + this.tag
    }
}

class C2 <: Comparable<C2> {
    let key: Int64
    let id: Int64
    init(key: Int64, id: Int64) { this.key = key; this.id = id }
    public func compare(that: C2): Ordering {
        return this.key.compare(that.key)
    }
}

@Test
class TestCmpContract {
    @TestCase
    func inPlaceSort(): Unit {
        let a0: Array<C> = [C(3), C(1), C(2)]
        sort<C>(a0, by: { x, y => x.v.compare(y.v) }, descending: false)
        @Expect(a0[0].v, 1)
        @Expect(a0[1].v, 2)
        @Expect(a0[2].v, 3)
    }

    @TestCase
    func cyclicSilent(): Unit {
        let b1: Array<C> = [C(2), C(0), C(1), C(2), C(0), C(1), C(1), C(0), C(2), C(2), C(0), C(1)]
        sort<C>(b1, by: cycCmp, descending: false)
        let out = b1.map<Int64>({ x => x.v })
        var asc = true
        for (j in 1..12) {
            if (out[j] < out[j-1]) { asc = false; break }
        }
        @Expect(asc, false)
    }

    @TestCase
    func traitorSilent(): Unit {
        callN = 0
        let c1: Array<C> = [C(0), C(1), C(2), C(0), C(1), C(2)]
        sort<C>(c1, by: traitorCmp, descending: false)
        let cout = c1.map<Int64>({ x => x.v })
        @Expect(cout[0], 0)
        @Expect(cout[1], 0)
        @Expect(cout[5], 2)
        @Expect(callN, 12)
    }

    @TestCase
    func lateThrowPermutation(): Unit {
        throwN = 0
        let d1: Array<C> = Array<C>(100, { i => C((i * 37) % 100) })
        let seen = Array<Bool>(100, repeat: false)
        var permOk = true
        var threw = false
        try {
            sort<C>(d1, by: lateThrowCmp, descending: false)
        } catch (e: IllegalStateException) {
            threw = true
            for (x in d1) {
                let v = x.v
                if (v < 0 || v >= 100 || seen[v]) { permOk = false }
                seen[v] = true
            }
        }
        @Expect(threw, true)
        @Expect(throwN, 60)
        @Expect(permOk, true)
    }

    @TestCase
    func alwaysEqLegal(): Unit {
        let e1: Array<C> = [C(3), C(1), C(2), C(0)]
        sort<C>(e1, by: { x, y => Ordering.EQ }, descending: false)
        @Expect(e1[0].v, 3)
        @Expect(e1[1].v, 1)
        @Expect(e1[2].v, 2)
        @Expect(e1[3].v, 0)
    }

    @TestCase
    func arraySortStable(): Unit {
        let f1: Array<C2> = Array<C2>(200, { i => C2(i / 50, i) })
        sort<C2>(f1, by: { x, y => x.key.compare(y.key) }, descending: false)
        var stableOk = true
        for (j in 1..200) {
            if (f1[j].key == f1[j-1].key && f1[j].id < f1[j-1].id) { stableOk = false; break }
        }
        @Expect(stableOk, true)
    }

    @TestCase
    func listSortStableTrue(): Unit {
        let f2 = ArrayList<C2>()
        for (i in 0..200) { f2.add(C2(i / 50, i)) }
        sort<C2>(f2, stable: true, descending: false)
        var f2Stable = true
        for (j in 1..200) {
            if (f2[j].key == f2[j-1].key && f2[j].id < f2[j-1].id) { f2Stable = false; break }
        }
        @Expect(f2Stable, true)
    }

    @TestCase
    func alwaysEqTreeMap(): Unit {
        let tmG = TreeMap<EqKey, Int64>()
        tmG.add(EqKey(1), 1)
        tmG.add(EqKey(2), 2)
        tmG.add(EqKey(3), 3)
        @Expect(tmG.size, 1)
        let gv = tmG.get(EqKey(1))
        @Expect(gv.isSome(), true)
        @Expect(gv.getOrThrow(), 3)
    }

    @TestCase
    func antiTreeSetUnreachable(): Unit {
        let tsH = TreeSet<AntiKey>()
        for (t in [1, 2, 3, 4]) { tsH.add(AntiKey(t)) }
        var hf = 0
        for (t in [1, 2, 3, 4]) {
            if (tsH.contains(AntiKey(t))) { hf += 1 }
        }
        @Expect(tsH.size, 4)
        @Expect(hf, 0)
    }

    @TestCase
    func antiTreeMapStuck(): Unit {
        let tmI = TreeMap<AntiKey, Int64>()
        for (t in [1, 2, 3, 4]) { tmI.add(AntiKey(t), t) }
        var imf = 0
        for (t in [1, 2, 3, 4]) {
            if (tmI.get(AntiKey(t)).isSome()) { imf += 1 }
        }
        let ikeys = tmI.keys().toArray().map<Int64>({ k => k.tag })
        let iRemoved = tmI.remove(AntiKey(1))
        @Expect(tmI.size, 4)
        @Expect(imf, 0)
        @Expect(ikeys.size, 4)
        @Expect(iRemoved.isNone(), true)
    }

    @TestCase
    func sameInstanceTwice(): Unit {
        let jk = AntiKey(9)
        let tsJ = TreeSet<AntiKey>()
        tsJ.add(jk)
        tsJ.add(jk)
        @Expect(tsJ.size, 2)
    }

    @TestCase
    func badHashLost(): Unit {
        let hmK = HashMap<BadHashKey2, Int64>()
        let k1 = BadHashKey2(7)
        let k2 = BadHashKey2(7)
        hmK.add(k1, 111)
        let kg = hmK.get(k2)
        @Expect(k1 == k2, true)
        @Expect(kg.isNone(), true)
    }
}
