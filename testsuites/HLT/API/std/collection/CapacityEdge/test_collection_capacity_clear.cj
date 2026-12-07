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

@Test
class TestCollectionCapacityClear {
    @TestCase
    func alClearKeepsCapacityAndReuses(): Unit {
        let a = ArrayList<Int64>()
        a.reserve(1000)
        let capBefore = a.capacity
        for (i in 1..7) { a.add(i) }
        a.clear()
        @Expect(a.size, 0)
        @Expect(a.capacity, capBefore)
        a.add(7)
        @Expect(a.size, 1)
        @Expect(a.get(0).getOrThrow(), 7)
    }

    @TestCase
    func alRemoveIfAllAndRange(): Unit {
        let b = ArrayList<Int64>([1, 2, 3])
        b.reserve(200)
        b.removeIf({ x => true })
        @Expect(b.size, 0)
        let e = ArrayList<Int64>([1, 2, 3, 4, 5])
        e.remove(1..3)
        @Expect(e.size, 3)
        @Expect(e.get(0).getOrThrow(), 1)
        @Expect(e.get(1).getOrThrow(), 4)
        @Expect(e.get(2).getOrThrow(), 5)
        let d = ArrayList<Int64>()
        d.removeIf({ x => true })
        @Expect(d.size, 0)
    }

    @TestCase
    func hmClearKeepsCapacityAndReuses(): Unit {
        let hm = HashMap<Int64, Int64>()
        hm.reserve(500)
        let hmCap = hm.capacity
        for (i in 1..6) { hm.add(i, i) }
        hm.clear()
        @Expect(hm.size, 0)
        @Expect(hm.capacity, hmCap)
        @Expect(hm.get(1).isNone(), true)
        hm.add(1, 11)
        @Expect(hm.get(1).getOrThrow(), 11)
        let hr = hm.removeIf({ k, v => true })
        @Expect(hm.size, 0)
    }

    @TestCase
    func hsTsClearAndReuse(): Unit {
        let hs = HashSet<Int64>()
        hs.reserve(300)
        let hsCap = hs.capacity
        for (i in 1..6) { hs.add(i) }
        hs.clear()
        @Expect(hs.size, 0)
        @Expect(hs.capacity, hsCap)
        @Expect(hs.contains(1), false)
        hs.add(1)
        @Expect(hs.size, 1)
        let ts = TreeSet<Int64>()
        for (i in 1..6) { ts.add(i) }
        ts.clear()
        @Expect(ts.size, 0)
        @Expect(ts.first.isNone(), true)
        @Expect(ts.last.isNone(), true)
        ts.add(3)
        @Expect(ts.first.getOrThrow(), 3)
    }

    @TestCase
    func hmAddAllDupLastWins(): Unit {
        let hm2 = HashMap<String, Int64>()
        let pairs = ArrayList<(String, Int64)>([("a", 1), ("b", 2), ("a", 9)])
        hm2.add(all: pairs)
        @Expect(hm2.size, 2)
        @Expect(hm2.get("b").getOrThrow(), 2)
        @Expect(hm2.get("a").getOrThrow(), 9)
        let hm3 = HashMap<Int64, Int64>()
        for (i in 1..4) { hm3.add(i, i * 10) }
        hm3.add(all: ArrayList<(Int64, Int64)>([(1, 100), (2, 200), (3, 300)]))
        @Expect(hm3.size, 3)
        @Expect(hm3.get(1).getOrThrow(), 100)
    }

    @TestCase
    func tmAddAllDupLastWinsOrder(): Unit {
        let tm2 = TreeMap<Int64, Int64>()
        tm2.add(all: ArrayList<(Int64, Int64)>([(3, 30), (1, 10), (3, 33), (2, 20)]))
        @Expect(tm2.size, 3)
        @Expect(tm2.get(3).getOrThrow(), 33)
        let sb = StringBuilder("[")
        for (p in tm2) { sb.append("${p[0]},") }
        sb.append("]")
        @Expect(sb.toString(), "[1,2,3,]")
    }

    @TestCase
    func alAddAllEdges(): Unit {
        let al = ArrayList<Int64>()
        al.add(all: al)
        @Expect(al.size, 0)
        let al2 = ArrayList<Int64>([1, 2])
        al2.add(all: ArrayList<Int64>())
        @Expect(al2, ArrayList<Int64>([1, 2]))
    }
}
