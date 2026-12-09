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

import std.unittest.*
import std.unittest.testmacro.*

struct EqOnly <: Equatable<EqOnly> {
    let v: Int64
    public init(v: Int64) { this.v = v }
    public operator func ==(that: EqOnly): Bool { return v == that.v }
}

struct RevCmp <: Comparable<RevCmp> {
    let v: Int64
    public init(v: Int64) { this.v = v }
    public func compare(that: RevCmp): Ordering {
        if (v > that.v) { return Ordering.LT }
        if (v < that.v) { return Ordering.GT }
        return Ordering.EQ
    }
}

struct Weight <: Comparable<Weight> & Hashable {
    let g: Int64
    public init(g: Int64) { this.g = g }
    public func compare(that: Weight): Ordering {
        if (g < that.g) { return Ordering.LT }
        if (g > that.g) { return Ordering.GT }
        return Ordering.EQ
    }
    public func hashCode(): Int64 { return g }
}

@Test
class TestOperatorDerivation {
    @TestCase
    func equatableManuallyImplementedNeDerived(): Unit {
        let e1 = EqOnly(1)
        let e2 = EqOnly(1)
        let e3 = EqOnly(2)
        @Expect(e1 == e2, true)
        @Expect(e1 == e3, false)
        @Expect(e1 != e3, true)
        @Expect(e1 != e2, false)
        @Expect(e1 == e1, true)
    }

    @TestCase
    func comparableDerivesAllSixFaithfully(): Unit {
        let r1 = RevCmp(1)
        let r2 = RevCmp(2)
        @Expect(r2 < r1, true)
        @Expect(r1 > r2, true)
        @Expect(r2 <= r1, true)
        @Expect(r1 <= r1, true)
        @Expect(r1 >= r2, true)
        @Expect(RevCmp(5) == RevCmp(5), true)
        @Expect(RevCmp(5) != RevCmp(6), true)
    }

    @TestCase
    func customComparableInAggregations(): Unit {
        let ws = [Weight(3), Weight(1), Weight(2)]
        @Expect(ws.iterator().max().getOrThrow().g, 3)
        @Expect(ws.iterator().min().getOrThrow().g, 1)
        @Expect(max(Weight(1), Weight(9), [Weight(4)]).g, 9)
        @Expect(ws.iterator().fold(Weight(0), { acc, w => if (w > acc) { w } else { acc } }).g, 3)
    }

    @TestCase
    func boxDelegatesCompareAndHash(): Unit {
        let b1 = Box<Weight>(Weight(5))
        let b2 = Box<Weight>(Weight(7))
        @Expect(b1 < b2, true)
        @Expect(Box<Weight>(Weight(5)) == Box<Weight>(Weight(5)), true)
        @Expect(b1 != b2, true)
        @Expect(b1.hashCode(), Box<Weight>(Weight(5)).hashCode())
    }

    @TestCase
    func nestedBoxDeepUnwrap(): Unit {
        let nested = Box<Box<Int64>>(Box<Int64>(7))
        @Expect(nested.value.value, 7)
        @Expect(nested == Box<Box<Int64>>(Box<Int64>(7)), true)
        let bset = [Box<Int64>(3), Box<Int64>(9), Box<Int64>(1)]
        @Expect(bset.iterator().max().getOrThrow().value, 9)
        @Expect(bset.iterator().min().getOrThrow().value, 1)
    }
}
