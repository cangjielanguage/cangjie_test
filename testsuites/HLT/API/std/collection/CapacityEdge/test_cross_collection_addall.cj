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
class TestCrossCollectionAddAll {
    @TestCase
    func addAllFromLinkedListAppends(): Unit {
        let al = ArrayList<Int64>([1, 2])
        let ll = LinkedList<Int64>([7, 8])
        al.add(all: ll)
        @Expect(al.size, 4)
        @Expect(al[0], 1)
        @Expect(al[1], 2)
        @Expect(al[2], 7)
        @Expect(al[3], 8)
    }

    @TestCase
    func addAllFromTreeSetInIterOrder(): Unit {
        let al = ArrayList<Int64>([1, 2])
        let ts = TreeSet<Int64>()
        ts.add(5)
        ts.add(1)
        ts.add(3)
        al.add(all: ts)
        @Expect(al.size, 5)
        @Expect(al[2], 1)
        @Expect(al[3], 3)
        @Expect(al[4], 5)
    }

    @TestCase
    func addAllFromHashSetSizeAndMembership(): Unit {
        let hs = HashSet<Int64>()
        hs.add(50)
        hs.add(60)
        let al = ArrayList<Int64>()
        al.add(all: hs)
        @Expect(al.size, 2)
        @Expect(al.contains(50), true)
        @Expect(al.contains(60), true)
    }

    @TestCase
    func addAllPairsToHashMap(): Unit {
        let hm = HashMap<Int64, Int64>()
        hm.add(1, 11)
        hm.add(2, 22)
        let pairs = ArrayList<(Int64, Int64)>()
        for (p in hm) { pairs.add(p) }
        let hm2 = HashMap<Int64, Int64>()
        hm2.add(all: pairs)
        @Expect(hm2.size, 2)
        @Expect(hm2.get(1).getOrThrow(), 11)
        @Expect(hm2.get(2).getOrThrow(), 22)
    }

    @TestCase
    func arrayDequeCap1ConstructorDefaultsTo8(): Unit {
        let dq = ArrayDeque<Int64>(1)
        @Expect(dq.capacity, 8)
        dq.addFirst(1)
        @Expect(dq.size, 1)
        @Expect(dq.first.getOrThrow(), 1)
        dq.addLast(2)
        @Expect(dq.size, 2)
        @Expect(dq.first.getOrThrow(), 1)
        @Expect(dq.last.getOrThrow(), 2)
        let arr = dq.toArray()
        @Expect(arr.size, 2)
        @Expect(arr[0], 1)
        @Expect(arr[1], 2)
    }

    @TestCase
    func arrayDequeReserveExactCapacity(): Unit {
        let dq = ArrayDeque<Int64>()
        dq.reserve(20)
        @Expect(dq.capacity, 20)
        dq.addFirst(1)
        @Expect(dq.capacity, 20)
        @Expect(dq.size, 1)
    }
}
