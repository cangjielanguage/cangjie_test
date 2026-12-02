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
class TestArrayListCloneEqual {
    @TestCase
    func cloneIsolation(): Unit {
        let a = ArrayList<Int64>([1, 2, 3])
        let b = a.clone()
        b.add(4)
        b[0] = 100
        @Expect(a, ArrayList<Int64>([1, 2, 3]))
        @Expect(b, ArrayList<Int64>([100, 2, 3, 4]))
    }

    @TestCase
    func cloneCapacityIndependentOfSize(): Unit {
        let a = ArrayList<Int64>([1, 2, 3])
        @Expect(a.clone().size, 3)
    }

    @TestCase
    func hashMapNestedCloneIsShallow(): Unit {
        let m = HashMap<Int64, ArrayList<Int64>>()
        let inner = ArrayList<Int64>([1, 2])
        m.add(1, inner)
        let mc = m.clone()
        let innerFromClone = mc.get(1).getOrThrow()
        innerFromClone.add(99)
        @Expect(inner.size, 3)
    }

    @TestCase
    func hashMapCloneTopLevelIsolated(): Unit {
        let m = HashMap<Int64, ArrayList<Int64>>()
        m.add(1, ArrayList<Int64>([1, 2]))
        let mc = m.clone()
        mc.add(2, ArrayList<Int64>([7]))
        @Expect(m.size, 1)
    }

    @TestCase
    func treeSetCloneIsolated(): Unit {
        let ts = TreeSet<Int64>()
        ts.add(3)
        ts.add(1)
        ts.add(2)
        let tsc = ts.clone()
        tsc.add(0)
        tsc.remove(1)
        @Expect(ts.contains(1), true)
        @Expect(ts.contains(0), false)
        @Expect(ts.size, 3)
    }

    @TestCase
    func treeMapCloneIsolated(): Unit {
        let tm = TreeMap<Int64, String>()
        tm.add(1, "a")
        tm.add(2, "b")
        let tmc = tm.clone()
        tm.add(0, "z")
        @Expect(tmc.size, 2)
        let (fk, fv) = tmc.first.getOrThrow()
        @Expect(fk, 1)
        @Expect(fv, "a")
    }

    @TestCase
    func equalityIgnoresCapacity(): Unit {
        let x = ArrayList<Int64>([1, 2, 3])
        let y = ArrayList<Int64>([1, 2, 3])
        y.reserve(100)
        @Expect(x == y, true)
    }

    @TestCase
    func equalityIsOrderSensitive(): Unit {
        let x = ArrayList<Int64>([1, 2, 3])
        let z = ArrayList<Int64>([2, 1, 3])
        @Expect(x != z, true)
    }

    @TestCase
    func hashMapEqualityOrderInsensitive(): Unit {
        let h1 = HashMap<Int64, Int64>()
        h1.add(1, 1)
        h1.add(2, 2)
        let h2 = HashMap<Int64, Int64>()
        h2.add(2, 2)
        h2.add(1, 1)
        @Expect(h1 == h2, true)
        let h3 = HashMap<Int64, Int64>()
        h3.add(1, 2)
        @Expect(h1 != h3, true)
    }

    @TestCase
    func setEqualityOrderInsensitive(): Unit {
        let s1 = HashSet<Int64>()
        s1.add(1)
        s1.add(2)
        let s2 = HashSet<Int64>()
        s2.add(2)
        s2.add(1)
        @Expect(s1 == s2, true)
        let t1 = TreeSet<Int64>()
        t1.add(1)
        t1.add(2)
        let t2 = TreeSet<Int64>()
        t2.add(2)
        t2.add(1)
        @Expect(t1 == t2, true)
    }

    @TestCase
    func linkedListEqualityAndCopyInitIsolation(): Unit {
        let l1 = LinkedList<Int64>()
        l1.addLast(1)
        l1.addLast(2)
        let l2 = LinkedList<Int64>()
        l2.addLast(1)
        l2.addLast(2)
        @Expect(l1 == l2, true)
        let lcopy = LinkedList<Int64>(l1)
        l1.addLast(3)
        @Expect(lcopy == LinkedList<Int64>([1, 2]), true)
        @Expect(l1 == LinkedList<Int64>([1, 2, 3]), true)
    }
}
