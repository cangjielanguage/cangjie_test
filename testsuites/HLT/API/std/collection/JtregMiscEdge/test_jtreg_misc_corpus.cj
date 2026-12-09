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

func freqH(a: ArrayList<Int64>, v: Int64): Int64 {
    var c = 0
    for (x in a) {
        if (x == v) { c += 1 }
    }
    return c
}

@Test
class TestJtregMiscCorpus {
    @TestCase
    func minMaxListContract(): Unit {
        let a = ArrayList<Int64>()
        for (v in [3, 1, 4, 1, 5, 9, 2, 6]) { a.add(v) }
        @Expect(max(a).getOrThrow(), 9)
        @Expect(min(a).getOrThrow(), 1)
    }

    @TestCase
    func minMaxEmpty(): Unit {
        let e = ArrayList<Int64>()
        @Expect(max(e).isNone(), true)
        @Expect(min(e).isNone(), true)
    }

    @TestCase
    func minMaxSingle(): Unit {
        let one = ArrayList<Int64>()
        one.add(7)
        @Expect(max(one).getOrThrow(), 7)
        @Expect(min(one).getOrThrow(), 7)
    }

    @TestCase
    func frequencyParity(): Unit {
        let f = ArrayList<Int64>()
        for (v in [1, 2, 2, 3, 2, 4]) { f.add(v) }
        @Expect(freqH(f, 2), 3)
        @Expect(freqH(f, 5), 0)
        @Expect(freqH(f, 1), 1)
        @Expect(contains<Int64>(2)(f), true)
        @Expect(contains<Int64>(5)(f), false)
        @Expect(count(f), 6)
    }

    @TestCase
    func disjointSemantics(): Unit {
        let x = ArrayList<Int64>()
        for (v in [1, 3, 5]) { x.add(v) }
        let y = ArrayList<Int64>()
        for (v in [2, 4, 6]) { y.add(v) }
        let z = ArrayList<Int64>()
        for (v in [9, 3]) { z.add(v) }
        var disXY = true
        for (v in x) {
            if (contains<Int64>(v)(y)) { disXY = false }
        }
        var hitXZ = false
        for (v in x) {
            if (contains<Int64>(v)(z)) { hitXZ = true }
        }
        @Expect(disXY, true)
        @Expect(hitXZ, true)
        @Expect(contains<Int64>(3)(x), true)
        @Expect(contains<Int64>(3)(y), false)
    }

    @TestCase
    func emptyNavigableForward(): Unit {
        let tm = TreeMap<Int64, Int64>()
        var cnt1 = 0
        for (_ in tm.forward(5, inclusive: true)) { cnt1 += 1 }
        let ts = TreeSet<Int64>()
        var cnt2 = 0
        for (_ in ts.forward(5, inclusive: false)) { cnt2 += 1 }
        @Expect(cnt1, 0)
        @Expect(cnt2, 0)
    }

    @TestCase
    func navigablePastMaxEmpty(): Unit {
        let tm = TreeMap<Int64, Int64>()
        for (k in 0..5) { tm.add(k, k) }
        var cnt = 0
        for (_ in tm.forward(100, inclusive: true)) { cnt += 1 }
        @Expect(cnt, 0)
    }

    @TestCase
    func treeCloneIndependent(): Unit {
        let src = TreeMap<Int64, Int64>()
        for (k in 0..20) { src.add(k, k * 3) }
        let cp = src.clone()
        let _ = src.add(99, 99)
        let _ = cp.remove(0)
        @Expect(cp.size, 19)
        @Expect(src.size, 21)
        var ok = true
        for (k in 1..20) {
            if (cp.get(k).getOrThrow() != k * 3) { ok = false }
        }
        @Expect(ok, true)
        @Expect(cp.get(99).isSome(), false)
        @Expect(src.get(0).isNone(), false)
    }

    @TestCase
    func hashMapToStringPresent(): Unit {
        let hm = HashMap<Int64, Int64>()
        hm.add(1, 2)
        let s = hm.toString()
        @Expect(s.contains("1"), true)
        @Expect(s.contains("2"), true)
    }
}
