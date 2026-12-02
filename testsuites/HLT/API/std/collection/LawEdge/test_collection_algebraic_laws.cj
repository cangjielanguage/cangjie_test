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

class ModelRng {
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

func isP(x: Int64): Bool {
    return x % 2 == 0
}

func isQ(x: Int64): Bool {
    return x % 3 == 0
}

func inc1(x: Int64): Int64 {
    return x + 1
}

func inc2(x: Int64): Int64 {
    return x + 2
}

func randList(rng: ModelRng, n: Int64): ArrayList<Int64> {
    let a = ArrayList<Int64>()
    for (_i in 0..n) { a.add(rng.below(20)) }
    return a
}

func ascCmp(x: Int64, y: Int64): Ordering {
    if (x < y) { return Ordering.LT }
    if (x > y) { return Ordering.GT }
    return Ordering.EQ
}

func lawSeeds(): ArrayList<Int64> {
    ArrayList<Int64>([20261128, 97, 314159])
}

@Test
class TestCollectionAlgebraicLaws {
    @TestCase
    func filterCompositionLaw(): Unit {
        for (sd in lawSeeds()) {
            let rng = ModelRng(sd)
            let a = randList(rng, rng.below(25) + 3)
            @Expect(a.filter(isP).filter(isQ) == a.filter({ x => isP(x) && isQ(x) }), true)
        }
    }

    @TestCase
    func mapPreservesSizeLaw(): Unit {
        for (sd in lawSeeds()) {
            let rng = ModelRng(sd)
            let a = randList(rng, rng.below(25) + 3)
            @Expect(a.map(inc1).size, a.size)
        }
    }

    @TestCase
    func mapCompositionLaw(): Unit {
        for (sd in lawSeeds()) {
            let rng = ModelRng(sd)
            let a = randList(rng, rng.below(25) + 3)
            @Expect(a.map(inc1).map(inc2) == a.map({ x => inc2(inc1(x)) }), true)
        }
    }

    @TestCase
    func skipTakeSliceLaw(): Unit {
        for (sd in lawSeeds()) {
            let rng = ModelRng(sd)
            let a = randList(rng, rng.below(25) + 3)
            let i = rng.below(a.size + 1)
            let j = rng.below(a.size + 1)
            let hi = if (i + j < a.size) { i + j } else { a.size }
            @Expect(a.skip(i).take(j) == a.slice(i..hi), true)
        }
    }

    @TestCase
    func takeSkipReconstructionLaw(): Unit {
        for (sd in lawSeeds()) {
            let rng = ModelRng(sd)
            let a = randList(rng, rng.below(25) + 3)
            let i = rng.below(a.size + 1)
            let joined = ArrayList<Int64>()
            joined.add(all: a.take(i))
            joined.add(all: a.skip(i))
            @Expect(joined == a, true)
        }
    }

    @TestCase
    func reverseInvolutionLaw(): Unit {
        for (sd in lawSeeds()) {
            let rng = ModelRng(sd)
            let a = randList(rng, rng.below(25) + 3)
            let r = a.clone()
            r.reverse()
            r.reverse()
            @Expect(r == a, true)
        }
    }

    @TestCase
    func foldMatchesManualLoopLaw(): Unit {
        for (sd in lawSeeds()) {
            let rng = ModelRng(sd)
            let a = randList(rng, rng.below(25) + 3)
            var manual = 0
            for (x in a) { manual += x }
            @Expect(a.fold(0, { acc, x => acc + x }), manual)
        }
    }

    @TestCase
    func stableSortKeepsEqualKeyOrderLaw(): Unit {
        for (sd in lawSeeds()) {
            let rng = ModelRng(sd)
            let a = randList(rng, rng.below(25) + 3)
            let pairs = ArrayList<(Int64, Int64)>()
            for (idx in 0..a.size) { pairs.add((a[idx] % 5, idx)) }
            let sortedPairs = pairs.clone()
            sortedPairs.sortBy(stable: true, comparator: { x, y => ascCmp(x[0], y[0]) })
            var stableOk = true
            for (t in 1..sortedPairs.size) {
                let prev = sortedPairs[t - 1]
                let cur = sortedPairs[t]
                if (prev[0] == cur[0] && prev[1] >= cur[1]) { stableOk = false }
            }
            @Expect(stableOk, true)
        }
    }

    @TestCase
    func setUnionCommutativeLaw(): Unit {
        for (sd in lawSeeds()) {
            let rng = ModelRng(sd)
            let hs1 = HashSet<Int64>()
            let hs2 = HashSet<Int64>()
            for (_i in 0..15) { hs1.add(rng.below(30)) }
            for (_i in 0..15) { hs2.add(rng.below(30)) }
            let c1 = hs1.clone()
            c1.add(all: hs2)
            let c2 = hs2.clone()
            c2.add(all: hs1)
            @Expect(c1 == c2, true)
        }
    }

    @TestCase
    func setAddRemoveIdentityLaw(): Unit {
        for (sd in lawSeeds()) {
            let rng = ModelRng(sd)
            let hs1 = HashSet<Int64>()
            for (_i in 0..15) { hs1.add(rng.below(30)) }
            let fresh = rng.below(100) + 1000
            let before = hs1.size
            let c = hs1.clone()
            c.add(fresh)
            c.remove(fresh)
            @Expect(c == hs1, true)
            @Expect(c.size, before)
        }
    }

    @TestCase
    func setAddIdempotentLaw(): Unit {
        for (sd in lawSeeds()) {
            let rng = ModelRng(sd)
            let hs1 = HashSet<Int64>()
            for (_i in 0..15) { hs1.add(rng.below(30)) }
            let fx = hs1.toArray()[0]
            let s1 = hs1.size
            let c = hs1.clone()
            c.add(fx)
            c.add(fx)
            @Expect(c.size, s1)
            @Expect(c.contains(fx), true)
        }
    }

    @TestCase
    func setCloneEquivalenceLaw(): Unit {
        for (sd in lawSeeds()) {
            let rng = ModelRng(sd)
            let hs1 = HashSet<Int64>()
            for (_i in 0..15) { hs1.add(rng.below(30)) }
            @Expect(hs1.clone() == hs1, true)
        }
    }

    @TestCase
    func setRemoveMissingNoopLaw(): Unit {
        for (sd in lawSeeds()) {
            let rng = ModelRng(sd)
            let hs1 = HashSet<Int64>()
            for (_i in 0..15) { hs1.add(rng.below(30)) }
            let missing = rng.below(100) + 2000
            let c = hs1.clone()
            c.remove(missing)
            @Expect(c == hs1, true)
        }
    }

    @TestCase
    func mapAddRemoveIdentityLaw(): Unit {
        for (sd in lawSeeds()) {
            let rng = ModelRng(sd)
            let hm1 = HashMap<Int64, Int64>()
            for (_i in 0..12) { hm1.add(rng.below(40), rng.below(40)) }
            let fk = rng.below(100) + 3000
            let fv = rng.below(100)
            let d = hm1.clone()
            d.add(fk, fv)
            d.remove(fk)
            @Expect(d == hm1, true)
        }
    }

    @TestCase
    func mapAddOverwriteEqualsReplaceLaw(): Unit {
        for (sd in lawSeeds()) {
            let rng = ModelRng(sd)
            let hm1 = HashMap<Int64, Int64>()
            for (_i in 0..12) { hm1.add(rng.below(40), rng.below(40)) }
            var ek = -1
            for (k in hm1.keys()) { ek = k; break }
            let ev = hm1.get(ek).getOrThrow()
            let d2 = hm1.clone()
            d2.add(ek, ev + 100)
            let d3 = hm1.clone()
            d3.replace(ek, ev + 100)
            @Expect(d2 == d3, true)
        }
    }

    @TestCase
    func mapKeysSizeMatchLaw(): Unit {
        for (sd in lawSeeds()) {
            let rng = ModelRng(sd)
            let hm1 = HashMap<Int64, Int64>()
            for (_i in 0..12) { hm1.add(rng.below(40), rng.below(40)) }
            var kc = 0
            for (_k in hm1.keys()) { kc += 1 }
            @Expect(kc, hm1.size)
        }
    }

    @TestCase
    func treeMapIterationAscendingLaw(): Unit {
        for (sd in lawSeeds()) {
            let rng = ModelRng(sd)
            let tm = TreeMap<Int64, Int64>()
            for (_i in 0..15) { tm.add(rng.below(50), rng.below(50)) }
            let iterKeys = ArrayList<Int64>()
            for (p in tm) { iterKeys.add(p[0]) }
            let sortedKeys = iterKeys.clone()
            sortedKeys.sortBy(stable: true, comparator: { x, y => ascCmp(x, y) })
            @Expect(iterKeys == sortedKeys, true)
        }
    }

    @TestCase
    func treeMapFirstLastExtremesLaw(): Unit {
        for (sd in lawSeeds()) {
            let rng = ModelRng(sd)
            let tm = TreeMap<Int64, Int64>()
            for (_i in 0..15) { tm.add(rng.below(50), rng.below(50)) }
            let iterKeys = ArrayList<Int64>()
            for (p in tm) { iterKeys.add(p[0]) }
            let sortedKeys = iterKeys.clone()
            sortedKeys.sortBy(stable: true, comparator: { x, y => ascCmp(x, y) })
            @Expect(tm.first.getOrThrow()[0], sortedKeys[0])
            @Expect(tm.last.getOrThrow()[0], sortedKeys[sortedKeys.size - 1])
        }
    }
}
