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

func probeUnit(body: () -> Unit): String {
    try {
        body()
        return "NO-THROW"
    } catch (e: Exception) {
        return "THROW ${e.toString()}"
    }
}

func tsAsc(s: TreeSet<Int64>): String {
    let sb = StringBuilder("[")
    for (x in s) { sb.append("${x},") }
    sb.append("]")
    return sb.toString()
}

@Test
class TestCollectionEntryViewRemoveIf {
    @TestCase
    func evMissingKeyEmptyView(): Unit {
        let m = HashMap<String, Int64>()
        let v = m.entryView("k")
        @Expect(v.value.isNone(), true)
        @Expect(m.size, 0)
    }

    @TestCase
    func evInsertViaView(): Unit {
        let m = HashMap<String, Int64>()
        let v = m.entryView("k")
        v.value = Some(42)
        let okIns = if (let Some(g) <- m.get("k")) { g == 42 } else { false }
        @Expect(okIns, true)
        @Expect(m.size, 1)
        @Expect(v.value.isSome(), true)
    }

    @TestCase
    func evDeleteViaViewAndReuse(): Unit {
        let m = HashMap<String, Int64>()
        m.add("k", 1)
        let v = m.entryView("k")
        v.value = None
        @Expect(m.size, 0)
        @Expect(m.get("k").isNone(), true)
        v.value = Some(7)
        let okRe = if (let Some(g) <- m.get("k")) { g == 7 } else { false }
        @Expect(okRe, true)
        @Expect(m.size, 1)
    }

    @TestCase
    func evExternalUpdateReflects(): Unit {
        let m = HashMap<String, Int64>()
        m.add("k", 1)
        let v = m.entryView("k")
        m["k"] = 8
        @Expect(v.value.isSome(), true)
    }

    @TestCase
    func evTmOrderedInsert(): Unit {
        let tm = TreeMap<Int64, String>()
        let tv2 = tm.entryView(2)
        tv2.value = Some("b")
        let tv1 = tm.entryView(1)
        tv1.value = Some("x")
        let firstKey = if (let Some(p) <- tm.first) { p[0] } else { -1 }
        @Expect(tm.size, 2)
        @Expect(firstKey, 1)
    }

    @TestCase
    func removeAllSelfKeysNoCme(): Unit {
        let hm = HashMap<Int64, Int64>()
        for (i in 1..5) { hm.add(i, i) }
        @Expect(probeUnit { => hm.remove(all: hm.keys()) }, "NO-THROW")
        @Expect(hm.size, 0)
    }

    @TestCase
    func removeAllSelfNoCme(): Unit {
        let hs = HashSet<Int64>()
        for (i in 1..5) { hs.add(i) }
        @Expect(probeUnit { => hs.remove(all: hs) }, "NO-THROW")
        @Expect(hs.size, 0)
    }

    @TestCase
    func viewUsableAfterExternalDelete(): Unit {
        let m = HashMap<String, Int64>()
        m.add("k", 1)
        let v = m.entryView("k")
        let _ = m.remove("k")
        @Expect(probeUnit { => let _ = v.value }, "NO-THROW")
    }

    @TestCase
    func hmRemoveIfMatrix(): Unit {
        let m2 = HashMap<Int64, Int64>()
        for (i in 1..9) { m2.add(i, i * 10) }
        m2.removeIf({ k, v => k % 2 == 0 })
        @Expect(m2.size, 4)
        @Expect(m2.get(2).isNone(), true)
        @Expect(m2.get(1).isSome(), true)
        @Expect(m2.get(7).isSome(), true)
        let m3 = HashMap<Int64, Int64>()
        for (i in 1..9) { m3.add(i, i) }
        m3.removeIf({ k, v => false })
        @Expect(m3.size, 8)
    }

    @TestCase
    func alRemoveIfMatrix(): Unit {
        let a = ArrayList<Int64>([1, 2, 3, 4, 5, 6])
        a.removeIf({ x => x % 2 == 0 })
        @Expect(a.size, 3)
        @Expect(a.get(0).getOrThrow(), 1)
        @Expect(a.get(1).getOrThrow(), 3)
        @Expect(a.get(2).getOrThrow(), 5)
        let b = ArrayList<Int64>([1, 2, 3])
        b.removeIf({ x => x > 100 })
        @Expect(b.size, 3)
        let c = ArrayList<Int64>([5, 1, 4, 2, 3])
        c.removeIf({ x => x >= 2 && x <= 4 })
        @Expect(c.get(0).getOrThrow(), 5)
        @Expect(c.get(1).getOrThrow(), 1)
    }

    @TestCase
    func hsTsRemoveIf(): Unit {
        let s = HashSet<Int64>()
        for (i in 1..9) { s.add(i) }
        s.removeIf({ x => x > 4 })
        @Expect(s.size, 4)
        @Expect(s.contains(5), false)
        @Expect(s.contains(4), true)
        let ts = TreeSet<Int64>()
        for (i in 1..9) { ts.add(i) }
        ts.removeIf({ x => x % 3 == 0 })
        @Expect(tsAsc(ts), "[1,2,4,5,7,8,]")
    }
}
