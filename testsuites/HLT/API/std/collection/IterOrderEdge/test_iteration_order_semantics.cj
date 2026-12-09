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

func listsEq64o(a: ArrayList<Int64>, b: ArrayList<Int64>): Bool {
    if (a.size != b.size) { return false }
    for (i in 0..a.size) {
        if (a[i] != b[i]) { return false }
    }
    return true
}

func listsEqStrO(a: ArrayList<String>, b: ArrayList<String>): Bool {
    if (a.size != b.size) { return false }
    for (i in 0..a.size) {
        if (a[i] != b[i]) { return false }
    }
    return true
}

@Test
class TestIterationOrderSemantics {
    @TestCase
    func hmKeysAndValuesViewOrderMatchMain(): Unit {
        let m = HashMap<Int64, Int64>()
        for (i in 0..20) { m.add(i, i * 10) }
        let mainK = ArrayList<Int64>()
        let mainV = ArrayList<Int64>()
        for (kv in m) {
            mainK.add(kv[0])
            mainV.add(kv[1])
        }
        let keysOrder = ArrayList<Int64>()
        for (k in m.keys()) { keysOrder.add(k) }
        let valuesOrder = ArrayList<Int64>()
        for (v in m.values()) { valuesOrder.add(v) }
        @Assert(listsEq64o(mainK, keysOrder))
        @Assert(listsEq64o(mainV, valuesOrder))
    }

    @TestCase
    func hmEntryViewInsertAtEnd(): Unit {
        let m2 = HashMap<String, Int64>()
        for (k in 1..11) { m2.add("k${k}", k) }
        let vnew = m2.entryView("kNEW")
        vnew.value = Some(99)
        let order = ArrayList<String>()
        for (kv in m2) { order.add(kv[0]) }
        let expected = ArrayList<String>()
        for (k in 1..11) { expected.add("k${k}") }
        expected.add("kNEW")
        @Assert(listsEqStrO(order, expected))
    }

    @TestCase
    func hmEntryViewExistingKeepsPosition(): Unit {
        let m3 = HashMap<String, Int64>()
        for (k in 1..11) { m3.add("k${k}", k) }
        let v3 = m3.entryView("k3")
        v3.value = Some(999)
        let order = ArrayList<String>()
        for (kv in m3) { order.add(kv[0]) }
        var matched = order.size == 10
        for (i in 0..10) {
            if (order[i] != "k${i + 1}") { matched = false }
        }
        @Assert(matched)
        @Expect(m3.get("k3").getOrThrow(), 999)
    }

    @TestCase
    func hmRemoveThenNewKeyFillsFirstFreeSlot(): Unit {
        let m4 = HashMap<String, Int64>()
        for (k in 1..11) { m4.add("k${k}", k) }
        let _ = m4.remove("k5")
        let _ = m4.add("kNEW", 999)
        let order = ArrayList<String>()
        for (kv in m4) { order.add(kv[0]) }
        let holeFill = ArrayList<String>()
        for (k in 1..5) { holeFill.add("k${k}") }
        holeFill.add("kNEW")
        for (k in 6..11) { holeFill.add("k${k}") }
        @Assert(listsEqStrO(order, holeFill))
    }

    @TestCase
    func hmRemoveEvensOddOrderPreserved(): Unit {
        let m5 = HashMap<Int64, Int64>()
        for (k in 1..41) { m5.add(k, k) }
        for (k in 1..41) {
            if (k % 2 == 0) { let _ = m5.remove(k) }
        }
        let odds = ArrayList<Int64>()
        for (kv in m5) { odds.add(kv[0]) }
        let oddsExpected = ArrayList<Int64>()
        for (k in 1..41) {
            if (k % 2 == 1) { oddsExpected.add(k) }
        }
        @Assert(listsEq64o(odds, oddsExpected))
    }

    @TestCase
    func hmCloneOrderPreservedAndIndependent(): Unit {
        let m6 = HashMap<String, Int64>()
        let ins6 = ArrayList<String>()
        for (i in 0..30) {
            let k = if (i % 2 == 0) { "w${29 - i}" } else { "q${i * 17 % 30}" }
            if (!m6.contains(k)) {
                m6.add(k, i)
                ins6.add(k)
            }
        }
        let c6 = m6.clone()
        let o6a = ArrayList<String>()
        for (kv in m6) { o6a.add(kv[0]) }
        let o6b = ArrayList<String>()
        for (kv in c6) { o6b.add(kv[0]) }
        @Assert(listsEqStrO(o6a, o6b))
        @Assert(listsEqStrO(o6a, ins6))
        let _ = c6.remove(o6b[0])
        @Expect(m6.size, ins6.size)
        @Expect(c6.size, ins6.size - 1)
    }

    @TestCase
    func hsCloneOrderPreserved(): Unit {
        let s7 = HashSet<String>()
        let ins7 = ArrayList<String>()
        for (i in 0..25) {
            let k = if (i % 2 == 0) { "p${24 - i}" } else { "r${i * 9 % 25}" }
            if (!s7.contains(k)) {
                s7.add(k)
                ins7.add(k)
            }
        }
        let c7 = s7.clone()
        let o7a = ArrayList<String>()
        for (v in s7) { o7a.add(v) }
        let o7b = ArrayList<String>()
        for (v in c7) { o7b.add(v) }
        @Assert(listsEqStrO(o7a, o7b))
        @Assert(listsEqStrO(o7a, ins7))
    }

    @TestCase
    func hmInitFromPairsSourceOrder(): Unit {
        let pairsSrc = ArrayList<(Int64, Int64)>()
        let ins8 = ArrayList<Int64>()
        for (i in 0..15) {
            let k = if (i % 2 == 0) { 29 - i } else { (i * 17) % 30 }
            if (!ins8.contains(k)) {
                pairsSrc.add((k, k * 2))
                ins8.add(k)
            }
        }
        let m8 = HashMap<Int64, Int64>(pairsSrc)
        let order = ArrayList<Int64>()
        for (kv in m8) { order.add(kv[0]) }
        @Assert(listsEq64o(order, ins8))
    }

    @TestCase
    func hsInitFromArrayListSourceOrder(): Unit {
        let src9 = ArrayList<String>()
        for (i in 0..12) { src9.add("v${11 - i}") }
        let s9 = HashSet<String>(src9)
        let order = ArrayList<String>()
        for (v in s9) { order.add(v) }
        @Assert(listsEqStrO(order, src9))
    }

    @TestCase
    func hmFromTreeMapPairsAscending(): Unit {
        let tm10 = TreeMap<Int64, Int64>()
        let insOrder = [5, 1, 9, 3, 7, 2, 8, 4, 6, 10]
        for (k in insOrder) { tm10.add(k, k) }
        let pairs10 = ArrayList<(Int64, Int64)>()
        for (kv in tm10) { pairs10.add((kv[0], kv[1])) }
        let m10 = HashMap<Int64, Int64>(pairs10)
        let order = ArrayList<Int64>()
        for (kv in m10) { order.add(kv[0]) }
        let asc = ArrayList<Int64>()
        for (k in 1..11) { asc.add(k) }
        @Assert(listsEq64o(order, asc))
    }

    @TestCase
    func hmInsertionOrderExact100MultiResize(): Unit {
        let m11 = HashMap<Int64, Int64>()
        for (k in 1..101) { m11.add(k, k) }
        let order = ArrayList<Int64>()
        for (kv in m11) { order.add(kv[0]) }
        let expected = ArrayList<Int64>()
        for (k in 1..101) { expected.add(k) }
        @Assert(listsEq64o(order, expected))
    }

    @TestCase
    func chmInsertionOrderSingleThread(): Unit {
        let chm = ConcurrentHashMap<Int64, Int64>()
        for (k in 1..31) { chm.add(k, k) }
        let order = ArrayList<Int64>()
        for (kv in chm) { order.add(kv[0]) }
        let expected = ArrayList<Int64>()
        for (k in 1..31) { expected.add(k) }
        @Assert(listsEq64o(order, expected))
    }

    @TestCase
    func chmOrderDeterministicRebuild(): Unit {
        let a = ConcurrentHashMap<Int64, Int64>()
        for (k in 1..31) { a.add(k, k) }
        let b = ConcurrentHashMap<Int64, Int64>()
        for (k in 1..31) { b.add(k, k) }
        let oa = ArrayList<Int64>()
        for (kv in a) { oa.add(kv[0]) }
        let ob = ArrayList<Int64>()
        for (kv in b) { ob.add(kv[0]) }
        @Assert(listsEq64o(oa, ob))
    }

    @TestCase
    func tmKeysViewAscending(): Unit {
        let tm = TreeMap<Int64, Int64>()
        let insOrder = [5, 1, 9, 3, 7, 2, 8, 4, 6, 10]
        for (k in insOrder) { tm.add(k, k) }
        let order = ArrayList<Int64>()
        for (k in tm.keys()) { order.add(k) }
        let asc = ArrayList<Int64>()
        for (k in 1..11) { asc.add(k) }
        @Assert(listsEq64o(order, asc))
    }
}
