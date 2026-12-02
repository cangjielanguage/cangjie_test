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

class EdgeHash <: Hashable & Equatable<EdgeHash> {
    let v: Int64
    let h: Int64
    init(v: Int64, h: Int64) {
        this.v = v
        this.h = h
    }
    public func hashCode(): Int64 {
        return h
    }
    public operator func ==(that: EdgeHash): Bool {
        return this.v == that.v
    }
}

func hashEdgeOk(h: Int64): Bool {
    let hm = HashMap<EdgeHash, Int64>()
    for (i in 0..100) { hm.add(EdgeHash(i, h), i) }
    for (i in 0..100) {
        let g = hm.get(EdgeHash(i, h))
        if (!hm.contains(EdgeHash(i, h)) || g.isNone() || g.getOrThrow() != i) { return false }
    }
    for (i in 0..50) { let _ = hm.remove(EdgeHash(i, h)) }
    if (hm.size != 50) { return false }
    for (i in 0..50) { hm.add(EdgeHash(i, h), i) }
    return hm.size == 100
}

@Test
class TestHashmapHashEdge {
    @TestCase
    func hashZero100Keys(): Unit {
        @Expect(hashEdgeOk(0), true)
    }

    @TestCase
    func hashNegativeOne(): Unit {
        @Expect(hashEdgeOk(-1), true)
    }

    @TestCase
    func hashInt64Min(): Unit {
        @Expect(hashEdgeOk(Int64.Min), true)
    }

    @TestCase
    func hashInt64Max(): Unit {
        @Expect(hashEdgeOk(Int64.Max), true)
    }

    @TestCase
    func mixedHashLookup(): Unit {
        let hm = HashMap<EdgeHash, Int64>()
        for (i in 0..50) { hm.add(EdgeHash(i, 0), i) }
        for (i in 50..101) { hm.add(EdgeHash(i, -1), i) }
        var ok = true
        for (i in 0..101) {
            if (!hm.contains(EdgeHash(i, 0))) { ok = false }
        }
        @Expect(hm.size, 101)
        @Expect(ok, true)
    }

    @TestCase
    func eqTrueHashDiffParity(): Unit {
        let hs = HashSet<EdgeHash>()
        hs.add(EdgeHash(1, 1))
        hs.add(EdgeHash(1, 2))
        @Expect(hs.size, 2)
        let hm = HashMap<EdgeHash, Int64>()
        hm.add(EdgeHash(1, 1), 10)
        hm.add(EdgeHash(1, 2), 20)
        @Expect(hm.size, 2)
        @Expect(hm.get(EdgeHash(1, 1)).isSome(), true)
        @Expect(hm.get(EdgeHash(1, 2)).isSome(), true)
    }

    @TestCase
    func reserveEdgesSilentNoOp(): Unit {
        let al = ArrayList<Int64>()
        for (i in 1..7) { al.add(i) }
        let alCap = al.capacity
        al.reserve(-1)
        al.reserve(0)
        al.reserve(2)
        @Expect(al.capacity, alCap)
        @Expect(al.size, 6)
        let hm = HashMap<Int64, Int64>()
        for (i in 1..7) { hm.add(i, i) }
        let hmCap = hm.capacity
        hm.reserve(-1)
        hm.reserve(0)
        @Expect(hm.capacity, hmCap)
        @Expect(hm.size, 6)
        let hs = HashSet<Int64>()
        for (i in 1..7) { hs.add(i) }
        let hsCap = hs.capacity
        hs.reserve(-1)
        @Expect(hs.capacity, hsCap)
        @Expect(hs.size, 6)
    }
}
