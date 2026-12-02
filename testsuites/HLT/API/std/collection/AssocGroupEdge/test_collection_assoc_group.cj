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

func groupByHandroll(pairs: ArrayList<(String, Int64)>): HashMap<String, Int64> {
    let counts = HashMap<String, Int64>()
    for (p in pairs) {
        let (k, _) = p
        let v = counts.entryView(k)
        let cur = if (let Some(c) <- v.value) { c } else { 0 }
        v.value = Some(cur + 1)
    }
    return counts
}

@Test
class TestCollectionAssocGroup {
    @TestCase
    func hmAddAllDupLastWins(): Unit {
        let hm = HashMap<String, Int64>()
        hm.add(all: ArrayList<(String, Int64)>([("a", 1), ("b", 2), ("a", 9)]))
        @Expect(hm.size, 2)
        @Expect(hm.get("a").getOrThrow(), 9)
    }

    @TestCase
    func collectHashMapDupLastWins(): Unit {
        let ch = collectHashMap(ArrayList<(String, Int64)>([("a", 1), ("b", 2), ("a", 9)]))
        @Expect(ch.size, 2)
        @Expect(ch.get("a").getOrThrow(), 9)
    }

    @TestCase
    func groupByViaEntryView(): Unit {
        let groups = groupByHandroll(ArrayList<(String, Int64)>([("a", 1), ("b", 2), ("a", 9)]))
        @Expect(groups.size, 2)
        @Expect(groups.get("a").getOrThrow(), 2)
        @Expect(groups.get("b").getOrThrow(), 1)
    }

    @TestCase
    func tmAddAllDupLastWinsOrder(): Unit {
        let tm = TreeMap<Int64, Int64>()
        tm.add(all: ArrayList<(Int64, Int64)>([(3, 30), (1, 10), (3, 33), (2, 20)]))
        @Expect(tm.size, 3)
        @Expect(tm.get(3).getOrThrow(), 33)
        let sb = StringBuilder("[")
        for (p in tm) { sb.append("${p[0]},") }
        sb.append("]")
        @Expect(sb.toString(), "[1,2,3,]")
    }

    @TestCase
    func associateKeysOf(): Unit {
        let assoc = collectHashMap(ArrayList<Int64>([1, 2, 3]).map({ x => (x * 10, x) }))
        @Expect(assoc.size, 3)
        @Expect(assoc.get(10).getOrThrow(), 1)
        @Expect(assoc.get(30).getOrThrow(), 3)
    }

    @TestCase
    func associateSingleKeyLastWins(): Unit {
        let assocDup = collectHashMap(ArrayList<Int64>([1, 2, 3]).map({ x => (1, x) }))
        @Expect(assocDup.size, 1)
        @Expect(assocDup.get(1).getOrThrow(), 3)
    }

    @TestCase
    func associateCollisionIdentity(): Unit {
        let inv = collectHashMap(ArrayList<Int64>([1, 2, 3]).map({ x => (x, x % 2) }))
        @Expect(inv.get(1).getOrThrow(), 1)
        @Expect(inv.get(3).getOrThrow(), 1)
        @Expect(inv.get(2).getOrThrow(), 0)
    }
}
