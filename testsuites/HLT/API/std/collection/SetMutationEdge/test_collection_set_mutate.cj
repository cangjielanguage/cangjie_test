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

func mkhs(lo: Int64, hi: Int64): HashSet<Int64> {
    let s = HashSet<Int64>()
    for (i in lo..hi + 1) { s.add(i) }
    return s
}

func mkts(lo: Int64, hi: Int64): TreeSet<Int64> {
    let s = TreeSet<Int64>()
    for (i in lo..hi + 1) { s.add(i) }
    return s
}

func tsStr(s: TreeSet<Int64>): String {
    let sb = StringBuilder("[")
    for (x in s) { sb.append("${x},") }
    sb.append("]")
    return sb.toString()
}

@Test
class TestCollectionSetMutate {
    @TestCase
    func hsRetainMatrix(): Unit {
        let hs = mkhs(1, 5)
        hs.retain(all: mkhs(1, 5).clone())
        @Expect(hs, mkhs(1, 5))
        let hs2 = mkhs(1, 5)
        hs2.retain(all: HashSet<Int64>())
        @Expect(hs2.size, 0)
        let hs3 = mkhs(1, 3)
        hs3.retain(all: mkhs(1, 9))
        @Expect(hs3, mkhs(1, 3))
        let hs4 = mkhs(1, 3)
        hs4.retain(all: mkhs(6, 9))
        @Expect(hs4.size, 0)
    }

    @TestCase
    func hsRetainSelfNoOp(): Unit {
        let hs = mkhs(1, 5)
        hs.retain(all: hs)
        @Expect(hs, mkhs(1, 5))
    }

    @TestCase
    func hsAddAllSelfIdempotent(): Unit {
        let hs = mkhs(1, 3)
        hs.add(all: hs)
        @Expect(hs, mkhs(1, 3))
    }

    @TestCase
    func hsRemoveAllSnapshotAndDisjoint(): Unit {
        let hs = mkhs(1, 4)
        hs.remove(all: hs.toArray())
        @Expect(hs.size, 0)
        let hs2 = mkhs(1, 5)
        hs2.remove(all: mkhs(6, 9))
        @Expect(hs2, mkhs(1, 5))
        let hm = HashMap<Int64, Int64>()
        for (i in 1..5) { hm.add(i, i) }
        let snapK = ArrayList<Int64>()
        for (k in hm.keys()) { snapK.add(k) }
        hm.remove(all: snapK)
        @Expect(hm.size, 0)
    }

    @TestCase
    func hsContainsAllMatrix(): Unit {
        let hs = mkhs(1, 3)
        @Expect(hs.contains(all: hs), true)
        @Expect(hs.contains(all: mkhs(2, 3)), true)
        @Expect(hs.contains(all: mkhs(1, 9)), false)
        @Expect(hs.contains(all: ArrayList<Int64>([1, 3])), true)
        @Expect(hs.contains(all: ArrayList<Int64>([1, 9])), false)
    }

    @TestCase
    func hsSubsetOfMatrix(): Unit {
        @Expect(mkhs(1, 3).subsetOf(mkhs(1, 5)), true)
        @Expect(mkhs(1, 9).subsetOf(mkhs(1, 3)), false)
        @Expect(mkhs(1, 5).subsetOf(mkhs(1, 5)), true)
        let e0 = HashSet<Int64>()
        @Expect(e0.subsetOf(e0), true)
        @Expect(e0.subsetOf(mkhs(1, 3)), true)
        @Expect(mkhs(1, 3).subsetOf(e0), false)
    }

    @TestCase
    func tsRetainOrder(): Unit {
        let ts1 = mkts(1, 5)
        ts1.retain(all: mkhs(2, 2))
        @Expect(tsStr(ts1), "[2,]")
        let ts2 = mkts(1, 5)
        ts2.retain(all: mkhs(4, 5))
        @Expect(tsStr(ts2), "[4,5,]")
        let ts3 = mkts(1, 5)
        ts3.retain(all: HashSet<Int64>())
        @Expect(ts3.size, 0)
    }

    @TestCase
    func tsRetainSelfNoOp(): Unit {
        let ts = mkts(1, 5)
        ts.retain(all: ts)
        @Expect(tsStr(ts), "[1,2,3,4,5,]")
    }

    @TestCase
    func tsRetainThenNavigate(): Unit {
        let ts = mkts(1, 9)
        ts.retain(all: mkhs(2, 4))
        @Expect(tsStr(ts), "[2,3,4,]")
        let nav = ts.forward(2, inclusive: true)
        var n = 0
        while (n < 100) {
            let o = nav.next()
            if (o.isNone()) { break }
            n += 1
        }
        @Expect(n, 3)
    }

    @TestCase
    func tsRemoveAllOrder(): Unit {
        let ts = mkts(1, 9)
        ts.remove(all: mkts(2, 4))
        @Expect(tsStr(ts), "[1,5,6,7,8,9,]")
    }

    @TestCase
    func tsSubsetOfMixed(): Unit {
        @Expect(mkts(1, 5).subsetOf(mkts(1, 5)), true)
        @Expect(mkts(1, 3).subsetOf(mkhs(1, 9)), true)
    }
}
