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
class TestIteratorAdversarial {
    @TestCase
    func arrayListIteratesAllThenNone(): Unit {
        let a = ArrayList<Int64>([1, 2, 3])
        let it = a.iterator()
        var got = ArrayList<Int64>()
        while (let Some(v) <- it.next()) {
            got.add(v)
        }
        @Expect(got, ArrayList<Int64>([1, 2, 3]))
        @Expect(it.next().isNone(), true)
    }

    @TestCase
    func arrayListIteratorCmeAfterAdd(): Unit {
        let a2 = ArrayList<Int64>([1, 2, 3, 4])
        let it2 = a2.iterator()
        let _ = it2.next()
        a2.add(99)
        var threw = false
        try {
            let _ = it2.next()
        } catch (e: ConcurrentModificationException) {
            threw = true
        }
        @Assert(threw)
    }

    @TestCase
    func arrayListIteratorCmeAfterRemove(): Unit {
        let a3 = ArrayList<Int64>([1, 2, 3, 4])
        let it3 = a3.iterator()
        let _ = it3.next()
        a3.remove(at: 0)
        var threw = false
        try {
            let _ = it3.next()
        } catch (e: ConcurrentModificationException) {
            threw = true
        }
        @Assert(threw)
    }

    @TestCase
    func arrayListIteratorCmeAfterClear(): Unit {
        let a4 = ArrayList<Int64>([1, 2, 3])
        let it4 = a4.iterator()
        a4.clear()
        var threw = false
        try {
            let _ = it4.next()
        } catch (e: ConcurrentModificationException) {
            threw = true
        }
        @Assert(threw)
    }

    @TestCase
    func hashMapIteratorRemoveReturnsCurrentEntry(): Unit {
        let m = HashMap<Int64, Int64>()
        for (i in 0..10) {
            m.add(i, i * 10)
        }
        let mit = m.iterator()
        let first = mit.next()
        let removed = mit.remove()
        @Expect(removed.isSome(), true)
        @Expect(removed.getOrThrow() == first.getOrThrow(), true)
        @Expect(m.size, 9)
        let (fk, fv) = first.getOrThrow()
        @Expect(fk >= 0 && fk < 10 && fv == fk * 10, true)
        @Expect(m.contains(fk), false)
    }

    @TestCase
    func hashMapIteratorRemoveThenContinue(): Unit {
        let m = HashMap<Int64, Int64>()
        for (i in 0..10) {
            m.add(i, i * 10)
        }
        let mit = m.iterator()
        let _ = mit.next()
        let _ = mit.remove()
        var nxtFound = false
        try {
            if (let Some(p) <- mit.next()) {
                nxtFound = true
            }
        } catch (e: Exception) {
            nxtFound = false
        }
        @Expect(nxtFound, true)
        var rest = 0
        try {
            while (let Some(p) <- mit.next()) {
                rest += 1
            }
        } catch (e: Exception) {
            rest = -1
        }
        @Expect(rest, 8)
    }

    @TestCase
    func hashMapIteratorRemoveBeforeNextThrows(): Unit {
        let m2 = HashMap<Int64, Int64>()
        for (i in 0..5) {
            m2.add(i, i)
        }
        let mit2 = m2.iterator()
        var threw = false
        try {
            let _ = mit2.remove()
        } catch (e: IllegalStateException) {
            threw = true
        }
        @Assert(threw)
        @Expect(m2.size, 5)
    }

    @TestCase
    func hashMapIteratorCmeAfterExternalAdd(): Unit {
        let m3 = HashMap<Int64, Int64>()
        for (i in 0..5) {
            m3.add(i, i)
        }
        let mit3 = m3.iterator()
        let _ = mit3.next()
        m3.add(100, 100)
        var threw = false
        try {
            let _ = mit3.next()
        } catch (e: ConcurrentModificationException) {
            threw = true
        }
        @Assert(threw)
    }

    @TestCase
    func hashMapIteratorCmeAfterExternalRemove(): Unit {
        let m4 = HashMap<Int64, Int64>()
        for (i in 0..5) {
            m4.add(i, i)
        }
        let mit4 = m4.iterator()
        let _ = mit4.next()
        let _ = m4.remove(0)
        var threw = false
        try {
            let _ = mit4.next()
        } catch (e: ConcurrentModificationException) {
            threw = true
        }
        @Assert(threw)
    }

    @TestCase
    func hashSetIteratorCmeAfterAdd(): Unit {
        let s = HashSet<Int64>()
        for (i in 0..5) {
            s.add(i)
        }
        let sit = s.iterator()
        let _ = sit.next()
        s.add(100)
        var threw = false
        try {
            let _ = sit.next()
        } catch (e: ConcurrentModificationException) {
            threw = true
        }
        @Assert(threw)
    }

    @TestCase
    func hashSetIteratorCmeAfterRemove(): Unit {
        let s = HashSet<Int64>()
        for (i in 0..5) {
            s.add(i)
        }
        let sit2 = s.iterator()
        let _ = sit2.next()
        let _ = s.remove(0)
        var threw = false
        try {
            let _ = sit2.next()
        } catch (e: ConcurrentModificationException) {
            threw = true
        }
        @Assert(threw)
    }
}
