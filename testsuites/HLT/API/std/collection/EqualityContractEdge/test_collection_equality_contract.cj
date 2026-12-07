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

func shuffled(rng: ModelRng, n: Int64): ArrayList<Int64> {
    let a = ArrayList<Int64>()
    for (i in 1..n + 1) { a.add(i) }
    for (i in 0..a.size - 1) {
        let j = i + rng.below(a.size - i)
        let tmp = a[i]
        a[i] = a[j]
        a[j] = tmp
    }
    return a
}

func buildHs(keys: ArrayList<Int64>): HashSet<Int64> {
    let s = HashSet<Int64>()
    for (k in keys) { s.add(k) }
    return s
}

func buildHm(keys: ArrayList<Int64>): HashMap<Int64, Int64> {
    let m = HashMap<Int64, Int64>()
    for (k in keys) { m.add(k, k * 10) }
    return m
}

@Test
class TestCollectionEqualityContract {
    @TestCase
    func hashSetInsertionOrderInsensitive(): Unit {
        let rng = ModelRng(777)
        let keys = shuffled(rng, 12)
        let hsa = buildHs(keys)
        let hsb = buildHs(shuffled(rng, 12))
        @Expect(hsa == hsb, true)
    }

    @TestCase
    func hashSetSmallOrderInsensitive(): Unit {
        let h1 = HashSet<Int64>()
        h1.add(1)
        h1.add(2)
        let h2 = HashSet<Int64>()
        h2.add(2)
        h2.add(1)
        @Expect(h1 == h2, true)
    }

    @TestCase
    func hashSetDisjointUnequal(): Unit {
        let h1 = HashSet<Int64>()
        h1.add(1)
        h1.add(2)
        let h3 = HashSet<Int64>()
        h3.add(2)
        h3.add(3)
        @Expect(h1 != h3, true)
    }

    @TestCase
    func hashSetEmptyEqual(): Unit {
        let e1 = HashSet<Int64>()
        let e2 = HashSet<Int64>()
        @Expect(e1 == e2, true)
    }

    @TestCase
    func hashSetDuplicateInsertCollapses(): Unit {
        let h4 = HashSet<Int64>()
        h4.add(1)
        h4.add(1)
        h4.add(2)
        let h2 = HashSet<Int64>()
        h2.add(2)
        h2.add(1)
        @Expect(h4 == h2, true)
    }

    @TestCase
    func arrayListOrderSensitiveUnequal(): Unit {
        let l1 = ArrayList<Int64>([1, 2])
        let l2 = ArrayList<Int64>([2, 1])
        @Expect(l1 != l2, true)
    }

    @TestCase
    func arrayListLengthNotIgnored(): Unit {
        let l3 = ArrayList<Int64>([1, 2, 2])
        let l4 = ArrayList<Int64>([1, 2])
        @Expect(l3 != l4, true)
    }

    @TestCase
    func hashMapInsertionOrderInsensitive(): Unit {
        let rng = ModelRng(777)
        let keysM = shuffled(rng, 10)
        let hma = buildHm(keysM)
        let hmb = buildHm(shuffled(rng, 10))
        @Expect(hma == hmb, true)
    }

    @TestCase
    func treeMapInsertionOrderInsensitive(): Unit {
        let t1 = TreeMap<Int64, Int64>()
        t1.add(2, 20)
        t1.add(1, 10)
        let t2 = TreeMap<Int64, Int64>()
        t2.add(1, 10)
        t2.add(2, 20)
        @Expect(t1 == t2, true)
    }

    @TestCase
    func arrayListLargeCloneEqual(): Unit {
        let rng = ModelRng(777)
        let alBig = ArrayList<Int64>()
        for (i in 1..200) { alBig.add(rng.below(50)) }
        let alBigClone = alBig.clone()
        @Expect(alBigClone == alBig, true)
    }

    @TestCase
    func arrayListOneRemovedUnequal(): Unit {
        let rng = ModelRng(777)
        let alBig = ArrayList<Int64>()
        for (i in 1..200) { alBig.add(rng.below(50)) }
        let alMut = alBig.clone()
        alMut.remove(at: alMut.size - 1)
        @Expect(alMut != alBig, true)
    }

    @TestCase
    func hashSetCloneIndependentOfMutation(): Unit {
        let hsBig = HashSet<Int64>()
        for (i in 1..101) { hsBig.add(i) }
        let hsBigC = hsBig.clone()
        hsBig.add(999)
        @Expect(hsBigC.size, 100)
        @Expect(hsBigC != hsBig, true)
    }
}
