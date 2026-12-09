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

enum ShapeT {
    | RandomInt
    | DescendingInt
    | AscendingInt
    | Ascending3RndExch
    | Ascending10RndAtEnd
    | AllEqual
    | DupsGalore
    | RandomWithDups
    | PseudoAscending
}

func buildT(s: ShapeT, len: Int64, rng: RngT): ArrayList<Int64> {
    let a = ArrayList<Int64>()
    match (s) {
        case RandomInt =>
            for (_ in 0..len) { a.add(rng.below(1000000)) }
        case DescendingInt =>
            for (i in 0..len) { a.add(len - i) }
        case AscendingInt =>
            for (i in 0..len) { a.add(i) }
        case Ascending3RndExch =>
            for (i in 0..len) { a.add(i) }
            for (_ in 0..3) {
                let x = rng.below(len)
                let y = rng.below(len)
                let t = a.get(x).getOrThrow()
                a[x] = a.get(y).getOrThrow()
                a[y] = t
            }
        case Ascending10RndAtEnd =>
            let endStart = if (len - 10 > 0) { len - 10 } else { 0 }
            for (i in 0..endStart) { a.add(i) }
            for (_ in endStart..len) { a.add(rng.below(endStart + 10)) }
        case AllEqual =>
            for (_ in 0..len) { a.add(666) }
        case DupsGalore =>
            for (_ in 0..len) { a.add(rng.below(4)) }
        case RandomWithDups =>
            for (_ in 0..len) { a.add(rng.below(len)) }
        case PseudoAscending =>
            for (i in 0..len) { a.add(i) }
    }
    return a
}

func histogramT(a: ArrayList<Int64>): HashMap<Int64, Int64> {
    let h = HashMap<Int64, Int64>()
    for (v in a) {
        let c = h.get(v)
        h.add(v, (if (c.isSome()) { c.getOrThrow() } else { 0 }) + 1)
    }
    return h
}

func histEqualT(x: HashMap<Int64, Int64>, y: HashMap<Int64, Int64>): Bool {
    if (x.size != y.size) { return false }
    for (kv in x) {
        let g = y.get(kv[0])
        if (g.isNone() || g.getOrThrow() != kv[1]) { return false }
    }
    return true
}

func nonDecreasingT(a: ArrayList<Int64>): Bool {
    for (i in 0..a.size - 1) {
        if (a.get(i).getOrThrow() > a.get(i + 1).getOrThrow()) { return false }
    }
    return true
}

func nonIncreasingT(a: ArrayList<Int64>): Bool {
    for (i in 0..a.size - 1) {
        if (a.get(i).getOrThrow() < a.get(i + 1).getOrThrow()) { return false }
    }
    return true
}

struct KVT {
    let key: Int64
    let seq: Int64
    init(key: Int64, seq: Int64) {
        this.key = key
        this.seq = seq
    }
}

func ascCmp(x: Int64, y: Int64): Ordering {
    if (x < y) { return Ordering.LT }
    if (x > y) { return Ordering.GT }
    return Ordering.EQ
}

func descCmp(x: Int64, y: Int64): Ordering {
    if (-x < -y) { return Ordering.LT }
    if (-x > -y) { return Ordering.GT }
    return Ordering.EQ
}

func sizesT(): Array<Int64> {
    return [1, 2, 3, 10, 32, 33, 100, 1024]
}

@Test
class TestTimSortArrayBuilderCorpus {
    @TestCase
    func stableRandomIntConserved(): Unit {
        var ok = true
        for (n in sizesT()) {
            let rng = RngT(666)
            let src = buildT(RandomInt, n, rng)
            let cp = ArrayList<Int64>(src)
            src.sortBy(stable: true, comparator: ascCmp)
            if (!nonDecreasingT(src) || src.size != n) { ok = false }
            if (!histEqualT(histogramT(src), histogramT(cp))) { ok = false }
        }
        @Expect(ok, true)
    }

    @TestCase
    func stableDescendingIntConserved(): Unit {
        var ok = true
        for (n in sizesT()) {
            let rng = RngT(666)
            let src = buildT(DescendingInt, n, rng)
            let cp = ArrayList<Int64>(src)
            src.sortBy(stable: true, comparator: ascCmp)
            if (!nonDecreasingT(src) || src.size != n) { ok = false }
            if (!histEqualT(histogramT(src), histogramT(cp))) { ok = false }
        }
        @Expect(ok, true)
    }

    @TestCase
    func stableAscendingIntConserved(): Unit {
        var ok = true
        for (n in sizesT()) {
            let rng = RngT(666)
            let src = buildT(AscendingInt, n, rng)
            let cp = ArrayList<Int64>(src)
            src.sortBy(stable: true, comparator: ascCmp)
            if (!nonDecreasingT(src) || src.size != n) { ok = false }
            if (!histEqualT(histogramT(src), histogramT(cp))) { ok = false }
        }
        @Expect(ok, true)
    }

    @TestCase
    func stableAsc3RndExchConserved(): Unit {
        var ok = true
        for (n in sizesT()) {
            let rng = RngT(666)
            let src = buildT(Ascending3RndExch, n, rng)
            let cp = ArrayList<Int64>(src)
            src.sortBy(stable: true, comparator: ascCmp)
            if (!nonDecreasingT(src) || src.size != n) { ok = false }
            if (!histEqualT(histogramT(src), histogramT(cp))) { ok = false }
        }
        @Expect(ok, true)
    }

    @TestCase
    func stableAsc10RndAtEndConserved(): Unit {
        var ok = true
        for (n in sizesT()) {
            let rng = RngT(666)
            let src = buildT(Ascending10RndAtEnd, n, rng)
            let cp = ArrayList<Int64>(src)
            src.sortBy(stable: true, comparator: ascCmp)
            if (!nonDecreasingT(src) || src.size != n) { ok = false }
            if (!histEqualT(histogramT(src), histogramT(cp))) { ok = false }
        }
        @Expect(ok, true)
    }

    @TestCase
    func stableAllEqualConserved(): Unit {
        var ok = true
        for (n in sizesT()) {
            let rng = RngT(666)
            let src = buildT(AllEqual, n, rng)
            let cp = ArrayList<Int64>(src)
            src.sortBy(stable: true, comparator: ascCmp)
            if (!nonDecreasingT(src) || src.size != n) { ok = false }
            if (!histEqualT(histogramT(src), histogramT(cp))) { ok = false }
        }
        @Expect(ok, true)
    }

    @TestCase
    func stableDupsGaloreConserved(): Unit {
        var ok = true
        for (n in sizesT()) {
            let rng = RngT(666)
            let src = buildT(DupsGalore, n, rng)
            let cp = ArrayList<Int64>(src)
            src.sortBy(stable: true, comparator: ascCmp)
            if (!nonDecreasingT(src) || src.size != n) { ok = false }
            if (!histEqualT(histogramT(src), histogramT(cp))) { ok = false }
        }
        @Expect(ok, true)
    }

    @TestCase
    func stableRandomWithDupsConserved(): Unit {
        var ok = true
        for (n in sizesT()) {
            let rng = RngT(666)
            let src = buildT(RandomWithDups, n, rng)
            let cp = ArrayList<Int64>(src)
            src.sortBy(stable: true, comparator: ascCmp)
            if (!nonDecreasingT(src) || src.size != n) { ok = false }
            if (!histEqualT(histogramT(src), histogramT(cp))) { ok = false }
        }
        @Expect(ok, true)
    }

    @TestCase
    func stablePseudoAscendingConserved(): Unit {
        var ok = true
        for (n in sizesT()) {
            let rng = RngT(666)
            let src = buildT(PseudoAscending, n, rng)
            let cp = ArrayList<Int64>(src)
            src.sortBy(stable: true, comparator: ascCmp)
            if (!nonDecreasingT(src) || src.size != n) { ok = false }
            if (!histEqualT(histogramT(src), histogramT(cp))) { ok = false }
        }
        @Expect(ok, true)
    }

    @TestCase
    func stabilityAllEqualSeqOrder(): Unit {
        var ok = true
        for (n in sizesT()) {
            let rng = RngT(666)
            let raw = buildT(AllEqual, n, rng)
            let kvs = ArrayList<KVT>()
            for (i in 0..raw.size) { kvs.add(KVT(raw.get(i).getOrThrow(), i)) }
            kvs.sortBy(stable: true, comparator: { x: KVT, y: KVT => ascCmp(x.key, y.key) })
            for (i in 0..kvs.size - 1) {
                let x = kvs.get(i).getOrThrow()
                let y = kvs.get(i + 1).getOrThrow()
                if (x.key == y.key && x.seq > y.seq) { ok = false }
            }
        }
        @Expect(ok, true)
    }

    @TestCase
    func stabilityDupsGaloreSeqOrder(): Unit {
        var ok = true
        for (n in sizesT()) {
            let rng = RngT(666)
            let raw = buildT(DupsGalore, n, rng)
            let kvs = ArrayList<KVT>()
            for (i in 0..raw.size) { kvs.add(KVT(raw.get(i).getOrThrow(), i)) }
            kvs.sortBy(stable: true, comparator: { x: KVT, y: KVT => ascCmp(x.key, y.key) })
            for (i in 0..kvs.size - 1) {
                let x = kvs.get(i).getOrThrow()
                let y = kvs.get(i + 1).getOrThrow()
                if (x.key == y.key && x.seq > y.seq) { ok = false }
            }
        }
        @Expect(ok, true)
    }

    @TestCase
    func stabilityRandomWithDupsSeqOrder(): Unit {
        var ok = true
        for (n in sizesT()) {
            let rng = RngT(666)
            let raw = buildT(RandomWithDups, n, rng)
            let kvs = ArrayList<KVT>()
            for (i in 0..raw.size) { kvs.add(KVT(raw.get(i).getOrThrow(), i)) }
            kvs.sortBy(stable: true, comparator: { x: KVT, y: KVT => ascCmp(x.key, y.key) })
            for (i in 0..kvs.size - 1) {
                let x = kvs.get(i).getOrThrow()
                let y = kvs.get(i + 1).getOrThrow()
                if (x.key == y.key && x.seq > y.seq) { ok = false }
            }
        }
        @Expect(ok, true)
    }

    @TestCase
    func unstableAllShapesConserved(): Unit {
        var ok = true
        let shapes: ArrayList<ShapeT> = ArrayList<ShapeT>()
        shapes.add(RandomInt)
        shapes.add(DescendingInt)
        shapes.add(AscendingInt)
        shapes.add(Ascending3RndExch)
        shapes.add(Ascending10RndAtEnd)
        shapes.add(AllEqual)
        shapes.add(DupsGalore)
        shapes.add(RandomWithDups)
        shapes.add(PseudoAscending)
        for (shp in shapes) {
            for (n in sizesT()) {
                let rng = RngT(666)
                let src = buildT(shp, n, rng)
                let cp = ArrayList<Int64>(src)
                let arr = src.toArray()
                sort(arr, stable: false)
                let res = ArrayList<Int64>(arr)
                if (!nonDecreasingT(res) || res.size != n) { ok = false }
                if (!histEqualT(histogramT(res), histogramT(cp))) { ok = false }
            }
        }
        @Expect(ok, true)
    }

    @TestCase
    func sortDescendingAllShapesConserved(): Unit {
        var ok = true
        let shapes: ArrayList<ShapeT> = ArrayList<ShapeT>()
        shapes.add(RandomInt)
        shapes.add(DescendingInt)
        shapes.add(AscendingInt)
        shapes.add(Ascending3RndExch)
        shapes.add(Ascending10RndAtEnd)
        shapes.add(AllEqual)
        shapes.add(DupsGalore)
        shapes.add(RandomWithDups)
        shapes.add(PseudoAscending)
        for (shp in shapes) {
            for (n in [33, 100, 1024]) {
                let rng = RngT(666)
                let src = buildT(shp, n, rng)
                let cp = ArrayList<Int64>(src)
                src.sortDescending()
                if (!nonIncreasingT(src) || src.size != n) { ok = false }
                if (!histEqualT(histogramT(src), histogramT(cp))) { ok = false }
            }
        }
        @Expect(ok, true)
    }

    @TestCase
    func keyDescendingConserved(): Unit {
        var ok = true
        let shapes: ArrayList<ShapeT> = ArrayList<ShapeT>()
        shapes.add(RandomInt)
        shapes.add(DescendingInt)
        shapes.add(AscendingInt)
        shapes.add(Ascending3RndExch)
        shapes.add(Ascending10RndAtEnd)
        shapes.add(AllEqual)
        shapes.add(DupsGalore)
        shapes.add(RandomWithDups)
        shapes.add(PseudoAscending)
        for (shp in shapes) {
            for (n in [33, 1024]) {
                let rng = RngT(666)
                let src = buildT(shp, n, rng)
                let cp = ArrayList<Int64>(src)
                src.sortBy(stable: true, comparator: descCmp)
                if (!nonIncreasingT(src)) { ok = false }
                if (!histEqualT(histogramT(src), histogramT(cp))) { ok = false }
            }
        }
        @Expect(ok, true)
    }

    @TestCase
    func stableUnstableAgree1024(): Unit {
        var ok = true
        let shapes: ArrayList<ShapeT> = ArrayList<ShapeT>()
        shapes.add(RandomInt)
        shapes.add(DescendingInt)
        shapes.add(AscendingInt)
        shapes.add(Ascending3RndExch)
        shapes.add(Ascending10RndAtEnd)
        shapes.add(AllEqual)
        shapes.add(DupsGalore)
        shapes.add(RandomWithDups)
        shapes.add(PseudoAscending)
        for (shp in shapes) {
            let rng = RngT(666)
            let src = buildT(shp, 1024, rng)
            let cp = ArrayList<Int64>(src)
            src.sortBy(stable: true, comparator: ascCmp)
            let arr = cp.toArray()
            sort(arr, stable: false)
            if (!histEqualT(histogramT(src), histogramT(ArrayList<Int64>(arr)))) { ok = false }
            for (i in 0..1024) {
                if (src.get(i).getOrThrow() != arr[i]) { ok = false }
            }
        }
        @Expect(ok, true)
    }
}
