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
class TestStructuralModContract {
    @TestCase
    func hmPutExistingDuringIterationNoCme(): Unit {
        let m = HashMap<Int64, Int64>()
        for (i in 0..10) { m.add(i, i * 10) }
        let it = m.iterator()
        let first = it.next()
        @Expect(first.getOrThrow()[0], 0)
        let _ = m.add(3, 999)
        let second = it.next()
        @Expect(second.isSome(), true)
        @Expect(second.getOrThrow()[0], 1)
        @Expect(second.getOrThrow()[1], 10)
        let rest = ArrayList<Int64>()
        while (let Some(p) <- it.next()) { rest.add(p[0]) }
        @Expect(rest, ArrayList<Int64>([2, 3, 4, 5, 6, 7, 8, 9]))
        @Expect(m.get(3).getOrThrow(), 999)
        @Expect(m.size, 10)
    }

    @TestCase
    func hsAddDuplicateDuringIterationNoCme(): Unit {
        let s = HashSet<Int64>()
        for (i in 0..10) { s.add(i) }
        let it = s.iterator()
        @Expect(it.next().getOrThrow(), 0)
        @Expect(s.add(3), false)
        @Expect(it.next().getOrThrow(), 1)
        let rest = ArrayList<Int64>()
        while (let Some(v) <- it.next()) { rest.add(v) }
        @Expect(rest, ArrayList<Int64>([2, 3, 4, 5, 6, 7, 8, 9]))
        @Expect(s.size, 10)
    }

    @TestCase
    func tsAddDuplicateDuringIterationNoCme(): Unit {
        let ts = TreeSet<Int64>()
        for (i in 0..10) { ts.add(i) }
        let it = ts.iterator()
        @Expect(it.next().getOrThrow(), 0)
        @Expect(ts.add(3), false)
        @Expect(it.next().getOrThrow(), 1)
        let rest = ArrayList<Int64>()
        while (let Some(v) <- it.next()) { rest.add(v) }
        @Expect(rest, ArrayList<Int64>([2, 3, 4, 5, 6, 7, 8, 9]))
        @Expect(ts.size, 10)
    }

    @TestCase
    func tmPutExistingDuringIterationNoCme(): Unit {
        let tm = TreeMap<Int64, Int64>()
        for (i in 0..10) { tm.add(i, i * 10) }
        let it = tm.iterator()
        @Expect(it.next().getOrThrow()[0], 0)
        let _ = tm.add(3, 999)
        let second = it.next()
        @Expect(second.getOrThrow()[0], 1)
        @Expect(second.getOrThrow()[1], 10)
        @Expect(tm.get(3).getOrThrow(), 999)
        @Expect(tm.size, 10)
    }

    @TestCase
    func tmKeysViewPutExistingNoCme(): Unit {
        let tm = TreeMap<Int64, Int64>()
        for (i in 0..10) { tm.add(i, i * 10) }
        let kit = tm.keys().iterator()
        @Expect(kit.next().getOrThrow(), 0)
        let _ = tm.add(5, 555)
        @Expect(kit.next().getOrThrow(), 1)
        @Expect(tm.get(5).getOrThrow(), 555)
        @Expect(tm.size, 10)
    }

    @TestCase
    func hmIterRemoveThenContainerRemoveSameKeyNoCme(): Unit {
        let m = HashMap<Int64, Int64>()
        for (i in 0..10) { m.add(i, i) }
        let it = m.iterator()
        let first = it.next()
        @Expect(first.getOrThrow()[0], 0)
        let removed = it.remove()
        @Expect(removed.getOrThrow()[0], 0)
        @Expect(m.size, 9)
        @Expect(m.remove(0).isNone(), true)
        @Expect(it.next().getOrThrow()[0], 1)
    }

    @TestCase
    func hmIterRemoveThenContainerRemoveOtherKeyCme(): Unit {
        let m = HashMap<Int64, Int64>()
        for (i in 0..10) { m.add(i, i) }
        let it = m.iterator()
        let _ = it.next()
        let _ = it.remove()
        let _ = m.remove(1)
        var threw = false
        try {
            let _ = it.next()
        } catch (e: ConcurrentModificationException) {
            threw = true
        }
        @Assert(threw)
    }

    @TestCase
    func tmRemoveFirstDuringForwardIterCme(): Unit {
        let tm = TreeMap<Int64, Int64>()
        for (i in 0..10) { tm.add(i, i) }
        let it = tm.iterator()
        let _ = it.next()
        @Expect(tm.removeFirst().getOrThrow()[0], 0)
        var threw = false
        try {
            let _ = it.next()
        } catch (e: ConcurrentModificationException) {
            threw = true
        }
        @Assert(threw)
    }

    @TestCase
    func tmRemoveLastDuringForwardIterCme(): Unit {
        let tm = TreeMap<Int64, Int64>()
        for (i in 0..10) { tm.add(i, i) }
        let it = tm.iterator()
        let _ = it.next()
        @Expect(tm.removeLast().getOrThrow()[0], 9)
        var threw = false
        try {
            let _ = it.next()
        } catch (e: ConcurrentModificationException) {
            threw = true
        }
        @Assert(threw)
    }

    @TestCase
    func chmPutExistingDuringWeakIterationNoThrow(): Unit {
        let chm = ConcurrentHashMap<Int64, Int64>()
        for (i in 0..10) { chm.add(i, i * 10) }
        let it = chm.iterator()
        var advanced = false
        while (let Some(p) <- it.next()) {
            advanced = true
            break
        }
        @Assert(advanced)
        let _ = chm.add(3, 999)
        var threw = false
        try {
            while (let Some(p) <- it.next()) { let _ = p }
        } catch (e: Exception) {
            threw = true
        }
        @Expect(threw, false)
        @Expect(chm.get(3).getOrThrow(), 999)
        @Expect(chm.size, 10)
    }

    @TestCase
    func hmValuesViewPutExistingNoCme(): Unit {
        let m = HashMap<Int64, Int64>()
        for (i in 0..10) { m.add(i, i * 10) }
        let vit = m.values().iterator()
        @Expect(vit.next().getOrThrow(), 0)
        let _ = m.add(4, 444)
        @Expect(vit.next().getOrThrow(), 10)
        @Expect(m.get(4).getOrThrow(), 444)
    }
}
