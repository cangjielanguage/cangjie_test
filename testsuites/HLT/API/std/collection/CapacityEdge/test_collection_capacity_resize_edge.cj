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

class FixedHash <: Hashable & Equatable<FixedHash> {
    let v: Int64
    init(v: Int64) {
        this.v = v
    }
    public func hashCode(): Int64 {
        7
    }
    public operator func ==(that: FixedHash): Bool {
        this.v == that.v
    }
}

@Test
class TestCollectionCapacityResizeEdge {
    @TestCase
    func hashMapCollisionResize64StepExact(): Unit {
        let hm = HashMap<FixedHash, Int64>()
        for (i in 0..64) {
            let old = hm.add(FixedHash(i), i)
            @Expect(old.isNone(), true)
            @Expect(hm.size, i + 1)
            let g = hm.get(FixedHash(i))
            @Expect(g.isSome(), true)
            @Expect(g.getOrThrow(), i)
        }
    }

    @TestCase
    func hashMapCollisionIterateAndRemove32(): Unit {
        let hm = HashMap<FixedHash, Int64>()
        for (i in 0..64) { hm.add(FixedHash(i), i) }
        var cnt = 0
        for (kv in hm) { cnt += 1 }
        @Expect(cnt, 64)
        for (i in 0..32) {
            let r = hm.remove(FixedHash(i))
            @Expect(r.isSome(), true)
            @Expect(r.getOrThrow(), i)
        }
        @Expect(hm.size, 32)
    }

    @TestCase
    func hashSetCollisionResize64Exact(): Unit {
        let hs = HashSet<FixedHash>()
        for (i in 0..64) {
            hs.add(FixedHash(i))
            @Expect(hs.size, i + 1)
            @Expect(hs.contains(FixedHash(i)), true)
        }
        var cnt = 0
        for (x in hs) { cnt += 1 }
        @Expect(cnt, 64)
    }

    @TestCase
    func arrayListGrowth200Exact(): Unit {
        let al = ArrayList<Int64>()
        for (i in 0..200) {
            al.add(i)
            @Expect(al[i], i)
        }
        @Expect(al.size, 200)
    }

    @TestCase
    func arrayListChurnLayoutExact(): Unit {
        let al = ArrayList<Int64>()
        for (i in 0..200) { al.add(i) }
        for (i in 0..50) { let _ = al.remove(at: 0) }
        for (i in 0..50) { al.add(1000 + i) }
        @Expect(al.size, 200)
        @Expect(al[0], 50)
        @Expect(al[149], 199)
        @Expect(al[150], 1000)
        @Expect(al[199], 1049)
    }

    @TestCase
    func arrayListReserveNonPositiveNoopUsable(): Unit {
        let al = ArrayList<Int64>()
        al.reserve(0)
        al.reserve(-5)
        al.reserve(Int64.Min)
        al.add(1)
        @Expect(al.size, 1)
        @Expect(al.get(0).getOrThrow(), 1)
    }

    @TestCase
    func arrayListReserve1MUsable(): Unit {
        let al = ArrayList<Int64>()
        al.reserve(1048576)
        al.add(5)
        @Expect(al.size, 1)
        @Expect(al.get(0).getOrThrow(), 5)
    }

    @TestCase
    func arrayDequeReserveNegativeUsable(): Unit {
        let dq = ArrayDeque<Int64>()
        dq.reserve(-1)
        dq.addLast(1)
        dq.addFirst(2)
        @Expect(dq.size, 2)
        @Expect(dq.removeFirst().getOrThrow(), 2)
        @Expect(dq.removeLast().getOrThrow(), 1)
    }
}
