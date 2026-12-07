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

class MutKey <: Hashable & Equatable<MutKey> {
    public var id: Int64
    init(id: Int64) {
        this.id = id
    }
    public func hashCode(): Int64 {
        return id
    }
    public operator func ==(that: MutKey): Bool {
        return this.id == that.id
    }
}

class BadHashKey <: Hashable & Equatable<BadHashKey> {
    let v: Int64
    init(v: Int64) {
        this.v = v
    }
    public func hashCode(): Int64 {
        return 42
    }
    public operator func ==(that: BadHashKey): Bool {
        return this.v == that.v
    }
}

@Test
class TestSetDictEdge {
    @TestCase
    func pythonSetOperatorEquivalences(): Unit {
        let a = HashSet<Int64>()
        a.add(1)
        a.add(2)
        a.add(3)
        let b = HashSet<Int64>()
        b.add(3)
        b.add(4)
        b.add(5)

        let union = a.clone()
        union.add(all: b)
        let wantUnion = HashSet<Int64>()
        wantUnion.add(1)
        wantUnion.add(2)
        wantUnion.add(3)
        wantUnion.add(4)
        wantUnion.add(5)
        @Expect(union == wantUnion, true)

        let inter = a.clone()
        inter.retain(all: b)
        let wantInter = HashSet<Int64>()
        wantInter.add(3)
        @Expect(inter == wantInter, true)

        let diff = a.clone()
        diff.remove(all: [3, 4, 5])
        let wantDiff = HashSet<Int64>()
        wantDiff.add(1)
        wantDiff.add(2)
        @Expect(diff == wantDiff, true)

        let sym = a.clone()
        sym.remove(all: [3, 4, 5])
        let symB = b.clone()
        symB.remove(all: [1, 2, 3])
        sym.add(all: symB)
        let wantSym = HashSet<Int64>()
        wantSym.add(1)
        wantSym.add(2)
        wantSym.add(4)
        wantSym.add(5)
        @Expect(sym == wantSym, true)
    }

    @TestCase
    func pythonDiscardParity(): Unit {
        let a = HashSet<Int64>()
        a.add(1)
        a.add(2)
        a.add(3)
        let disc = a.clone()
        @Expect(disc.remove(999), false)
        @Expect(disc == a, true)
    }

    @TestCase
    func openjdkMutableKeyTrapParity(): Unit {
        let m = HashMap<MutKey, String>()
        let key = MutKey(1)
        m.add(key, "v")
        key.id = 2
        @Expect(m.contains(MutKey(1)), false)
        @Expect(m.contains(MutKey(2)), false)
        @Expect(m.size, 1)
        var iterCount = 0
        var iterId = -1
        for (kv in m) {
            let (k, _) = kv
            iterId = k.id
            iterCount += 1
        }
        @Expect(iterCount, 1)
        @Expect(iterId, 2)
    }

    @TestCase
    func stringKeyEdges(): Unit {
        let sm = HashMap<String, Int64>()
        sm.add("", 0)
        sm.add("仓颉", 1)
        sm.add("a\u{0000}b", 2)
        @Expect(sm.get("").getOrThrow(), 0)
        @Expect(sm.get("仓颉").getOrThrow(), 1)
        @Expect(sm.get("a\u{0000}b").getOrThrow(), 2)
        let _ = sm.remove("仓颉")
        @Expect(sm.size, 2)
        @Expect(sm.contains("仓颉"), false)
    }

    @TestCase
    func openjdkHeavyHashDegradation(): Unit {
        let heavy = HashMap<BadHashKey, Int64>()
        for (i in 0..5000) {
            heavy.add(BadHashKey(i), i)
        }
        @Expect(heavy.size, 5000)
        var okH = true
        for (i in 0..5000) {
            if (heavy.get(BadHashKey(i)).getOrThrow() != i) {
                okH = false
                break
            }
        }
        @Expect(okH, true)
        for (i in 0..2500) {
            let _ = heavy.remove(BadHashKey(i))
        }
        @Expect(heavy.size, 2500)
        @Expect(heavy.contains(BadHashKey(0)), false)
        @Expect(heavy.contains(BadHashKey(4999)), true)
    }
}
