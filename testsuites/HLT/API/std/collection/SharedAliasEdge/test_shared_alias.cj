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

class SharedItem <: Hashable & Equatable<SharedItem> {
    var v: Int64
    init(v: Int64) {
        this.v = v
    }
    public func hashCode(): Int64 {
        return 42
    }
    public operator func ==(that: SharedItem): Bool {
        return this.v == that.v
    }
}

@Test
class TestSharedElementAliasing {
    @TestCase
    func mutationThroughOneRefVisibleEverywhere(): Unit {
        let shared = SharedItem(1)
        let other = SharedItem(2)
        let hs = HashSet<SharedItem>()
        hs.add(shared)
        hs.add(other)
        let hm = HashMap<SharedItem, Int64>()
        hm.add(shared, 100)
        hm.add(other, 200)
        let ll = LinkedList<SharedItem>()
        ll.addLast(shared)
        ll.addLast(other)
        shared.v = 99
        @Expect(hs.contains(shared), true)
        @Expect(hm.get(shared).getOrThrow(), 100)
        var llSeen = false
        for (x in ll) {
            if (x.v == 99) { llSeen = true }
        }
        @Expect(llSeen, true)
    }

    @TestCase
    func removeInOneContainerLeavesOthersIndependent(): Unit {
        let shared = SharedItem(1)
        let other = SharedItem(2)
        let hs = HashSet<SharedItem>()
        hs.add(shared)
        hs.add(other)
        let hm = HashMap<SharedItem, Int64>()
        hm.add(shared, 100)
        hm.add(other, 200)
        let ll = LinkedList<SharedItem>()
        ll.addLast(shared)
        ll.addLast(other)
        let _ = hs.remove(shared)
        @Expect(hs.size, 1)
        @Expect(hs.contains(shared), false)
        @Expect(hm.size, 2)
        @Expect(ll.size, 2)
        let _ = hm.remove(shared)
        @Expect(hm.size, 1)
        @Expect(ll.size, 2)
    }

    @TestCase
    func objectsAliveNoDangling(): Unit {
        let shared = SharedItem(1)
        let other = SharedItem(2)
        let ll = LinkedList<SharedItem>()
        ll.addLast(shared)
        ll.addLast(other)
        shared.v = 99
        @Expect(other.v, 2)
        @Expect(shared.v, 99)
        @Expect(ll.size, 2)
    }

    @TestCase
    func equalValueDistinctInstancesCollapse(): Unit {
        let a = SharedItem(50)
        let b = SharedItem(50)
        let hs = HashSet<SharedItem>()
        hs.add(a)
        hs.add(b)
        @Expect(hs.size, 1)
    }

    @TestCase
    func toArraySnapshotHoldsSameRefs(): Unit {
        let shared = SharedItem(1)
        let ll = LinkedList<SharedItem>()
        ll.addLast(shared)
        let snap = ll.toArray()
        snap[0].v = 777
        @Expect(ll.first.getOrThrow().v, 777)
    }
}
