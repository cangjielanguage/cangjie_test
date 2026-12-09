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
import std.collection.concurrent.*
import std.unittest.*
import std.unittest.testmacro.*

@Test
class TestCollectionSemanticGaps {
    @TestCase
    func chmEntryViewSameKeyReentry(): Unit {
        let m = ConcurrentHashMap<Int64, Int64>()
        m.add(1, 10)
        var threw = false
        try {
            m.entryView(1, { ev: MapEntryView<Int64, Int64> =>
                let _ = m.add(1, 20)
            })
        } catch (e: Exception) {
            threw = true
        }
        @Expect(threw, false)
        @Expect(m.get(1).getOrThrow(), 20)
        @Expect(m.size, 1)
    }

    @TestCase
    func chmEntryViewDiffKeyAdd(): Unit {
        let m = ConcurrentHashMap<Int64, Int64>()
        m.add(1, 10)
        var threw = false
        try {
            m.entryView(1, { ev: MapEntryView<Int64, Int64> =>
                let _ = m.add(2, 20)
            })
        } catch (e: Exception) {
            threw = true
        }
        @Expect(threw, false)
        @Expect(m.get(1).getOrThrow(), 10)
        @Expect(m.get(2).getOrThrow(), 20)
        @Expect(m.size, 2)
    }

    @TestCase
    func chmEntryViewNestedDiffKey(): Unit {
        let m = ConcurrentHashMap<Int64, Int64>()
        m.add(1, 10)
        m.add(3, 30)
        var threw = false
        try {
            m.entryView(1, { ev1: MapEntryView<Int64, Int64> =>
                m.entryView(3, { ev2: MapEntryView<Int64, Int64> =>
                    ev2.value = Some(33)
                })
            })
        } catch (e: Exception) {
            threw = true
        }
        @Expect(threw, false)
        @Expect(m.get(3).getOrThrow(), 33)
        @Expect(m.size, 2)
    }

    @TestCase
    func chmEntryViewSameKeyRemove(): Unit {
        let m = ConcurrentHashMap<Int64, Int64>()
        m.add(1, 10)
        var threw = false
        try {
            m.entryView(1, { ev: MapEntryView<Int64, Int64> =>
                let _ = m.remove(1)
            })
        } catch (e: Exception) {
            threw = true
        }
        @Expect(threw, false)
        @Expect(m.size, 0)
    }

    @TestCase
    func longStringKeysExact(): Unit {
        var longKey = "K"
        for (_ in 0..13) { longKey = longKey + longKey }
        let hm = HashMap<String, Int64>()
        hm.add(longKey, 1)
        @Expect(hm.get(longKey).getOrThrow(), 1)
        @Expect(hm.get("short").isNone(), true)
        let _ = hm.remove(longKey)
        @Expect(hm.size, 0)
        let tm = TreeMap<String, Int64>()
        tm.add(longKey, 1)
        @Expect(tm.get(longKey).getOrThrow(), 1)
        let _ = tm.remove(longKey)
        @Expect(tm.size, 0)
    }

    @TestCase
    func unicodeKeysExact(): Unit {
        let hm = HashMap<String, Int64>()
        let keys = ["中文键", "絵文字key", "emoji🦀", "combining é", "\u{1F600}", "a\u{0}b"]
        var ok = true
        for (i in 0..keys.size) {
            hm.add(keys[i], i)
        }
        for (i in 0..keys.size) {
            let g = hm.get(keys[i])
            if (g.isNone() || g.getOrThrow() != i) { ok = false }
        }
        @Expect(ok, true)
        @Expect(hm.size, keys.size)
        let hs = HashSet<String>()
        for (k in keys) { hs.add(k) }
        @Expect(hs.size, keys.size)
        @Expect(hs.contains("emoji🦀"), true)
        @Expect(hs.contains("\u{1F600}"), true)
    }

    @TestCase
    func resize4096InsertionOrder(): Unit {
        let hm = HashMap<Int64, Int64>()
        var orderOk = true
        for (k in 0..4096) {
            hm.add(k, k)
            if (hm.size != k + 1) { orderOk = false }
        }
        @Expect(orderOk, true)
        var cnt = 0
        for (kv in hm) {
            if (kv[0] != cnt) { orderOk = false }
            cnt += 1
        }
        @Expect(cnt, 4096)
        @Expect(orderOk, true)
    }

    @TestCase
    func treeSetForwardMarkReadd(): Unit {
        let ts = TreeSet<Int64>()
        for (k in 0..10) { ts.add(k * 10) }
        let _ = ts.remove(50)
        let _ = ts.add(50)
        var ok = true
        var n = 0
        for (v in ts.forward(50, inclusive: true)) {
            if (n == 0 && v != 50) { ok = false }
            n += 1
        }
        @Expect(n, 5)
        @Expect(ok, true)
    }

    @TestCase
    func treeSetForwardFreshAfterMutation(): Unit {
        let ts = TreeSet<Int64>()
        for (k in 0..10) { ts.add(k * 10) }
        let snap1 = ArrayList<Int64>()
        for (v in ts.forward(40, inclusive: true)) { snap1.add(v) }
        let _ = ts.add(45)
        let _ = ts.remove(40)
        let snap2 = ArrayList<Int64>()
        for (v in ts.forward(40, inclusive: true)) { snap2.add(v) }
        let snap3 = ArrayList<Int64>()
        for (v in ts.forward(45, inclusive: true)) { snap3.add(v) }
        @Expect(snap1.size, 6)
        @Expect(snap2.size, 6)
        @Expect(snap2.get(0).getOrThrow(), 45)
        @Expect(snap3.size, 6)
        @Expect(snap3.get(0).getOrThrow(), 45)
    }

    @TestCase
    func treeSetForwardNewMax(): Unit {
        let ts = TreeSet<Int64>()
        for (k in 0..5) { ts.add(k) }
        var cnt1 = 0
        for (_ in ts.forward(4, inclusive: true)) { cnt1 += 1 }
        let _ = ts.add(9)
        var cnt2 = 0
        for (_ in ts.forward(4, inclusive: true)) { cnt2 += 1 }
        @Expect(cnt1, 1)
        @Expect(cnt2, 2)
    }
}
