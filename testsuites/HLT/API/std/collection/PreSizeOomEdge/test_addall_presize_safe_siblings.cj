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

class LyingHuge <: Collection<Int64> {
    public prop size: Int64 {
        get() { 1_000_000_000_000_000_000 }
    }
    public func isEmpty(): Bool { false }
    public func toArray(): Array<Int64> {
        [7, 7, 7]
    }
    public func iterator(): Iterator<Int64> {
        HugeIter()
    }
}

class HugeIter <: Iterator<Int64> {
    var pos: Int64 = 0
    public func next(): Option<Int64> {
        if (pos >= 3) { return None }
        pos += 1
        return Some(7)
    }
}

class LyingHugePairs <: Collection<(Int64, Int64)> {
    public prop size: Int64 {
        get() { 1_000_000_000_000_000_000 }
    }
    public func isEmpty(): Bool { false }
    public func toArray(): Array<(Int64, Int64)> {
        [(1, 11), (2, 12), (3, 13)]
    }
    public func iterator(): Iterator<(Int64, Int64)> {
        HugePairIter()
    }
}

class HugePairIter <: Iterator<(Int64, Int64)> {
    var pos: Int64 = 0
    public func next(): Option<(Int64, Int64)> {
        if (pos >= 3) { return None }
        pos += 1
        return Some((pos, pos * 10))
    }
}

@Test
class TestPreSizeSafeSiblings {
    @TestCase
    func hashSetAddAllHugeDeclaredSafe(): Unit {
        let hs = HashSet<Int64>()
        hs.add(all: LyingHuge())
        @Expect(hs.size, 1)
    }

    @TestCase
    func treeMapAddAllHugeDeclaredSafe(): Unit {
        let tm = TreeMap<Int64, Int64>()
        tm.add(all: LyingHugePairs())
        @Expect(tm.size, 3)
    }

    @TestCase
    func treeSetAddAllHugeDeclaredSafe(): Unit {
        let ts = TreeSet<Int64>()
        ts.add(all: LyingHuge())
        @Expect(ts.size, 1)
    }

    @TestCase
    func honestSourceAddAllUnaffected(): Unit {
        let hs = HashSet<Int64>()
        hs.add(all: ArrayList<Int64>([1, 2, 3]))
        @Expect(hs.size, 3)
    }
}
