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
class TestHashSetOps {
    @TestCase
    func addDuplicateFalseNewTrue(): Unit {
        let s = HashSet<Int64>()
        for (i in 0..10) {
            s.add(i)
        }
        @Expect(s.add(5), false)
        @Expect(s.add(100), true)
    }

    @TestCase
    func retainSelfKeepsAll(): Unit {
        let s = HashSet<Int64>()
        for (i in 0..10) {
            s.add(i)
        }
        s.add(100)
        let snapshot = s.clone()
        s.retain(all: snapshot)
        @Expect(s.size, snapshot.size)
    }

    @TestCase
    func retainIntersection(): Unit {
        let s = HashSet<Int64>()
        for (i in 0..10) {
            s.add(i)
        }
        s.add(100)
        let keep = HashSet<Int64>()
        keep.add(0)
        keep.add(1)
        keep.add(999)
        s.retain(all: keep)
        @Expect(s.size, 2)
        @Expect(s.contains(0) && s.contains(1), true)
        @Expect(s.contains(2), false)
    }

    @TestCase
    func retainEmptyClears(): Unit {
        let s = HashSet<Int64>()
        s.add(1)
        s.retain(all: HashSet<Int64>())
        @Expect(s.isEmpty(), true)
    }

    @TestCase
    func subsetOfMatrix(): Unit {
        let a = HashSet<Int64>()
        a.add(1)
        a.add(2)
        let b = HashSet<Int64>()
        b.add(1)
        b.add(2)
        b.add(3)
        @Expect(a.subsetOf(b), true)
        @Expect(a.subsetOf(a), true)
        @Expect(b.subsetOf(a), false)
        let empty = HashSet<Int64>()
        @Expect(empty.subsetOf(a), true)
        @Expect(a.subsetOf(empty), false)
    }

    @TestCase
    func addAllDeduplicates(): Unit {
        let src = ArrayList<Int64>([1, 1, 2, 2, 3])
        let t = HashSet<Int64>()
        t.add(all: src)
        @Expect(t.size, 3)
    }

    @TestCase
    func removeAllPartialMissing(): Unit {
        let src = ArrayList<Int64>([1, 1, 2, 2, 3])
        let t = HashSet<Int64>()
        t.add(all: src)
        t.remove(all: [3, 999])
        @Expect(t.size, 2)
        @Expect(t.contains(1) && t.contains(2), true)
    }

    @TestCase
    func removeReturnsBool(): Unit {
        let src = ArrayList<Int64>([1, 1, 2, 2, 3])
        let t = HashSet<Int64>()
        t.add(all: src)
        @Expect(t.remove(1), true)
        @Expect(t.remove(1), false)
    }

    @TestCase
    func cloneIsolationBothDirections(): Unit {
        let src = ArrayList<Int64>([1, 1, 2, 2, 3])
        let t = HashSet<Int64>()
        t.add(all: src)
        t.remove(all: [3, 999])
        t.remove(1)
        let c = t.clone()
        c.add(77)
        @Expect(t.contains(77), false)
        @Expect(t.size, 1)
        t.add(5)
        @Expect(c.contains(5), false)
    }

    @TestCase
    func selfReferenceAddAndRetainSafe(): Unit {
        let selfSet = HashSet<Int64>()
        selfSet.add(1)
        selfSet.add(2)
        selfSet.add(all: selfSet)
        @Expect(selfSet.size, 2)
        selfSet.retain(all: selfSet)
        @Expect(selfSet.size, 2)
    }

    @TestCase
    func retainLargeIntersection(): Unit {
        let bigA = HashSet<Int64>()
        let bigB = HashSet<Int64>()
        for (i in 0..1000) {
            bigA.add(i)
        }
        for (i in 500..1500) {
            bigB.add(i)
        }
        bigA.retain(all: bigB)
        @Expect(bigA.size, 500)
        var ok = true
        for (i in 500..1000) {
            if (!bigA.contains(i)) {
                ok = false
            }
        }
        @Expect(ok, true)
    }
}
