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

class AllEq <: Comparable<AllEq> {
    let v: Int64
    init(v: Int64) { this.v = v }
    public func compare(other: AllEq): Ordering {
        return Ordering.EQ
    }
}

class Cyc <: Comparable<Cyc> {
    let v: Int64
    init(v: Int64) { this.v = v }
    public func compare(other: Cyc): Ordering {
        if (this.v == 1 && other.v == 2) { return Ordering.LT }
        if (this.v == 2 && other.v == 3) { return Ordering.LT }
        if (this.v == 3 && other.v == 1) { return Ordering.LT }
        return Ordering.GT
    }
}

class Boom <: Comparable<Boom> {
    let v: Int64
    init(v: Int64) { this.v = v }
    public func compare(other: Boom): Ordering {
        if (this.v == 2 || other.v == 2) {
            throw IllegalArgumentException("boom on 2")
        }
        if (this.v < other.v) { return Ordering.LT }
        if (this.v > other.v) { return Ordering.GT }
        return Ordering.EQ
    }
}

@Test
class TestCollectionComparatorEdge {
    @TestCase
    func allEqTreeMapLastWins(): Unit {
        let tm = TreeMap<AllEq, Int64>()
        tm.add(AllEq(1), 1)
        tm.add(AllEq(2), 2)
        tm.add(AllEq(3), 3)
        @Expect(tm.size, 1)
        @Expect(tm.get(AllEq(1)).getOrThrow(), 3)
        @Expect(tm.first.getOrThrow()[1], 3)
    }

    @TestCase
    func allEqTreeSetDedup(): Unit {
        let ts = TreeSet<AllEq>()
        ts.add(AllEq(1))
        ts.add(AllEq(2))
        ts.add(AllEq(3))
        @Expect(ts.size, 1)
        @Expect(ts.contains(AllEq(1)), true)
    }

    @TestCase
    func allEqIterateTerminates(): Unit {
        let tm = TreeMap<AllEq, Int64>()
        tm.add(AllEq(1), 1)
        var c = 0
        let it = tm.iterator()
        while (c < 10) {
            let o = it.next()
            if (o.isNone()) { break }
            c += 1
        }
        @Expect(c, 1)
    }

    @TestCase
    func cycComparatorNoCorruption(): Unit {
        let tm = TreeMap<Cyc, Int64>()
        tm.add(Cyc(1), 1)
        tm.add(Cyc(2), 2)
        tm.add(Cyc(3), 3)
        @Expect(tm.size, 3)
        var c = 0
        let it = tm.iterator()
        while (c < 10) {
            let o = it.next()
            if (o.isNone()) { break }
            c += 1
        }
        @Expect(c, 3)
        @Expect(tm.first.isSome(), true)
        @Expect(tm.last.isSome(), true)
    }

    @TestCase
    func comparatorThrowAtomic(): Unit {
        let tm = TreeMap<Boom, Int64>()
        tm.add(Boom(1), 1)
        var threw = false
        try {
            tm.add(Boom(2), 2)
        } catch (e: IllegalArgumentException) {
            threw = true
        }
        @Expect(threw, true)
        @Expect(tm.size, 1)
    }

    @TestCase
    func containerUsableAfterComparatorThrow(): Unit {
        let tm = TreeMap<Boom, Int64>()
        tm.add(Boom(1), 1)
        try {
            tm.add(Boom(2), 2)
        } catch (e: IllegalArgumentException) {
        }
        tm.add(Boom(3), 3)
        @Expect(tm.size, 2)
        @Expect(tm.get(Boom(3)).getOrThrow(), 3)
    }
}
