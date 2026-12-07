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
class TestDocConformance {
    @TestCase
    func arrayListGetOobReturnsNone(): Unit {
        let al = ArrayList<Int64>([10, 20, 30])
        @Expect(al.get(5).isNone(), true)
        @Expect(al.get(-1).isNone(), true)
        @Expect(al.get(3).isNone(), true)
        @Expect(al.get(1).getOrThrow(), 20)
    }

    @TestCase
    func arrayListRemoveAtOobThrowsAsDeclared(): Unit {
        let al = ArrayList<Int64>([10, 20, 30])
        var threw = false
        var msg = ""
        try {
            let _ = al.remove(at: 5)
        } catch (e: IndexOutOfBoundsException) {
            threw = true
            msg = e.message
        }
        @Assert(threw)
        @Expect(msg.contains("Invalid index '5'"), true)
    }

    @TestCase
    func hashMapAddReturnsOldValueOption(): Unit {
        let hm = HashMap<String, Int64>()
        @Expect(hm.add("first", 1).isNone(), true)
        @Expect(hm.add("first", 2).getOrThrow(), 1)
        @Expect(hm.get("first").getOrThrow(), 2)
    }

    @TestCase
    func hashSetAddReturnsBool(): Unit {
        let hs = HashSet<String>()
        @Expect(hs.add("a"), true)
        @Expect(hs.add("a"), false)
        @Expect(hs.size, 1)
    }

    @TestCase
    func arrayQueuePeekNonConsumingEmptyNone(): Unit {
        let aq = ArrayQueue<Int64>()
        @Expect(aq.peek().isNone(), true)
        aq.add(10)
        aq.add(20)
        @Expect(aq.peek().getOrThrow(), 10)
        @Expect(aq.size, 2)
    }

    @TestCase
    func arrayQueueRemoveEmptyReturnsNone(): Unit {
        let aq = ArrayQueue<Int64>()
        @Expect(aq.remove().isNone(), true)
    }

    @TestCase
    func forInModifyThrowsCme(): Unit {
        let al = ArrayList<Int64>()
        for (i in 0..5) { al.add(i) }
        var threw = false
        try {
            for (x in al) { al.add(99) }
        } catch (e: ConcurrentModificationException) { threw = true }
        @Expect(threw, true)
    }

    @TestCase
    func keysViewIterateModifyThrowsCme(): Unit {
        let hm = HashMap<Int64, Int64>()
        for (i in 0..5) { hm.add(i, i) }
        var threw = false
        try {
            for (k in hm.keys()) { hm.add(100, 100) }
        } catch (e: ConcurrentModificationException) { threw = true }
        @Expect(threw, true)
    }

    @TestCase
    func removeIfPredicateModifyThrowsCme(): Unit {
        let hm = HashMap<Int64, Int64>()
        for (i in 0..5) { hm.add(i, i) }
        var threw = false
        try {
            hm.removeIf({ k, v => hm.add(200, 200); false })
        } catch (e: ConcurrentModificationException) { threw = true }
        @Expect(threw, true)
    }

    @TestCase
    func hashMapIteratorRemoveExemptFromCme(): Unit {
        let hm = HashMap<Int64, Int64>()
        for (i in 0..5) { hm.add(i, i) }
        var ok = true
        try {
            let it = hm.iterator()
            var n = it.next()
            while (n.isSome()) {
                it.remove()
                n = it.next()
            }
        } catch (e: ConcurrentModificationException) { ok = false }
        @Expect(ok, true)
        @Expect(hm.size, 0)
    }

    @TestCase
    func cmeMessageIsEmptyParity(): Unit {
        let al = ArrayList<Int64>()
        for (i in 0..3) { al.add(i) }
        var msg = "UNSET"
        try {
            for (x in al) { al.add(9) }
        } catch (e: ConcurrentModificationException) { msg = e.message }
        @Expect(msg, "")
    }

    @TestCase
    func intersperseEmptyListDefectPin(): Unit {
        let empty = ArrayList<Int64>()
        let r = empty.intersperse(99)
        @Expect(r.size, 0)
    }
}
