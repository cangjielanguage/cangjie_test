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

public class MKey <: Comparable<MKey> {
    public var k: Int64
    public init(k: Int64) {
        this.k = k
    }
    public func compare(other: MKey): Ordering {
        if (this.k < other.k) { return Ordering.LT }
        if (this.k > other.k) { return Ordering.GT }
        return Ordering.EQ
    }
    public func toString(): String {
        "${k}"
    }
}

func tmStr(tm: TreeMap<MKey, String>): String {
    let sb = StringBuilder("[")
    for (p in tm) { sb.append("${p[0].k}:${p[1]},") }
    sb.append("]")
    return sb.toString()
}

@Test
class TestSortedMutableKey {
    @TestCase
    func mutatedKeyGetByNewPosition(): Unit {
        let k1 = MKey(1)
        let k2 = MKey(2)
        let tm = TreeMap<MKey, String>()
        tm.add(k1, "a")
        tm.add(k2, "b")
        k1.k = 5
        @Expect(tm.get(k1).isSome(), true)
        @Expect(tm.get(MKey(3)).isSome(), false)
    }

    @TestCase
    func unmovedKeyStrandedAfterDrift(): Unit {
        let k1 = MKey(1)
        let k2 = MKey(2)
        let tm = TreeMap<MKey, String>()
        tm.add(k1, "a")
        tm.add(k2, "b")
        k1.k = 5
        @Expect(tm.get(k2).isSome(), false)
        @Expect(tm.contains(k2), false)
        @Expect(tm.size, 2)
    }

    @TestCase
    func iterationAfterDriftTerminates(): Unit {
        let k1 = MKey(1)
        let k2 = MKey(2)
        let tm = TreeMap<MKey, String>()
        tm.add(k1, "a")
        tm.add(k2, "b")
        k1.k = 5
        @Expect(tmStr(tm), "[5:a,2:b,]")
        @Expect(tm.first.isSome(), true)
        @Expect(tm.last.isSome(), true)
    }

    @TestCase
    func addNewKeyAfterDrift(): Unit {
        let k1 = MKey(1)
        let k2 = MKey(2)
        let tm = TreeMap<MKey, String>()
        tm.add(k1, "a")
        tm.add(k2, "b")
        k1.k = 5
        tm.add(MKey(3), "c")
        @Expect(tm.size, 3)
        @Expect(tmStr(tm), "[3:c,5:a,2:b,]")
    }

    @TestCase
    func removeDriftedOldKeyNoop(): Unit {
        let k1 = MKey(1)
        let k2 = MKey(2)
        let tm = TreeMap<MKey, String>()
        tm.add(k1, "a")
        tm.add(k2, "b")
        k1.k = 5
        let removed = tm.remove(k2)
        @Expect(removed.isNone(), true)
        @Expect(tm.size, 2)
    }

    @TestCase
    func treeSetMutatedKeyParity(): Unit {
        let k10 = MKey(10)
        let k20 = MKey(20)
        let ts = TreeSet<MKey>()
        ts.add(k10)
        ts.add(k20)
        k10.k = 30
        @Expect(ts.size, 2)
        @Expect(ts.contains(k10), true)
        @Expect(ts.contains(k20), false)
        ts.add(MKey(30))
        @Expect(ts.size, 2)
        @Expect(ts.first.isSome(), true)
        @Expect(ts.last.isSome(), true)
    }
}
