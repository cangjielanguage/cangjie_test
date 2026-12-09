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

class CountingIter <: Iterator<Int64> {
    let items: Array<Int64>
    var idx: Int64 = 0
    var calls: Int64 = 0
    init(items: Array<Int64>) { this.items = items }
    public func next(): Option<Int64> {
        calls += 1
        if (idx < items.size) {
            let v = items[idx]
            idx += 1
            return Some(v)
        }
        return None<Int64>
    }
}

class QuasiInfinite <: Iterator<Int64> {
    var idx: Int64 = 0
    let cap: Int64
    init(cap: Int64) { this.cap = cap }
    public func next(): Option<Int64> {
        if (idx < cap) {
            idx += 1
            return Some(idx)
        }
        return None<Int64>
    }
}

func drainToSum(it: Iterator<Int64>): Int64 {
    return it.fold(0, { acc, v => acc + v })
}

@Test
class TestIteratorSkipTakeAlias {

    @TestCase
    func skipOrigUnchanged(): Unit {
        let it = CountingIter([1, 2, 3, 4, 5])
        let skipped = it.skip(2)
        @Expect(skipped.next().getOrThrow(), 3)
        @Expect(it.next().getOrThrow(), 1)
    }

    @TestCase
    func takeOrigUnchanged(): Unit {
        let it = CountingIter([1, 2, 3, 4, 5])
        let taken = it.take(2)
        @Expect(taken.next().getOrThrow(), 1)
        @Expect(it.next().getOrThrow(), 1)
    }

    @TestCase
    func takeEqSizeReturnsSameObject(): Unit {
        let it = CountingIter([1, 2, 3])
        let taken = it.take(3)
        @Expect(refEq(taken, it), true)
    }


    @TestCase
    func negativeArgsThrowEagerly(): Unit {
        @AssertThrows[IllegalArgumentException]({ let _ = CountingIter([1, 2, 3]).skip(-1) })
        @AssertThrows[IllegalArgumentException]({ let _ = CountingIter([1, 2, 3]).take(-1) })
        @AssertThrows[IllegalArgumentException]({ let _ = CountingIter([1, 2, 3]).step(0) })
        @AssertThrows[IllegalArgumentException]({ let _ = CountingIter([1, 2, 3]).step(-1) })
    }

    @TestCase
    func middleOpsAreLazy(): Unit {
        let s = CountingIter([1, 2, 3, 4, 5])
        let sk = s.skip(2)
        @Expect(s.calls, 0)
        @Expect(sk.next().getOrThrow(), 3)
        @Expect(s.calls, 3)
        let t = CountingIter([1, 2, 3, 4, 5])
        let tk = t.take(3)
        @Expect(t.calls, 0)
        @Expect(tk.next().getOrThrow(), 1)
        @Expect(t.calls, 1)
        let m = CountingIter([1, 2, 3]).map({ v: Int64 => v * 10 })
        @Expect(drainToSum(m.take(1)), 10)
    }

    @TestCase
    func zipTruncatesAndStaysLazy(): Unit {
        let a = CountingIter([1, 2, 3])
        let b = CountingIter([10, 20, 30, 40, 50])
        @Expect(a.zip(b).count(), 3)
        @Expect(b.calls <= 4, true)
    }

    @TestCase
    func concatLazilyTouchesSecond(): Unit {
        let second = CountingIter([7, 8])
        let c = CountingIter([1, 2, 3]).concat(second)
        @Expect(drainToSum(c.take(3)), 6)
        @Expect(second.calls, 0)
        @Expect(drainToSum(c), 15)
        @Expect(second.calls, 3)
    }

    @TestCase
    func emptyAggregatesMatchRust(): Unit {
        let e = Array<Int64>(0, { i => 0 })
        @Expect(e.iterator().all({ v => v > 0 }), true)
        @Expect(e.iterator().any({ v => v > 0 }), false)
        @Expect(e.iterator().none({ v => v > 0 }), true)
        @Expect(e.iterator().contains(1), false)
        @Expect(e.iterator().first().isNone(), true)
        @Expect(e.iterator().last().isNone(), true)
        @Expect(e.iterator().max().isNone(), true)
        @Expect(e.iterator().min().isNone(), true)
        @Expect(e.iterator().reduce({ a, b => a + b }).isNone(), true)
        @Expect(e.iterator().fold(7, { acc, v => acc + v }), 7)
    }

    @TestCase
    func shortCircuitConsumption(): Unit {
        let a = CountingIter([1, 2, 3, 4, 5])
        @Expect(a.any({ v => v > 2 }), true)
        @Expect(a.calls, 3)
        let c = CountingIter([1, 2, 3, 4, 5])
        @Expect(c.contains(3), true)
        @Expect(c.calls, 3)
        let c2 = CountingIter([1, 2, 3, 4])
        @Expect(c2.contains(2), true)
        @Expect(drainToSum(c2), 7)
    }

    @TestCase
    func infiniteTerminationByTake(): Unit {
        let qi = QuasiInfinite(1000000)
        @Expect(qi.take(5).count(), 5)
        @Expect(qi.idx, 5)
    }

    @TestCase
    func atConsumesThroughElement(): Unit {
        let it = CountingIter([1, 2, 3, 4, 5])
        @Expect(it.at(2).getOrThrow(), 3)
        @Expect(it.next().getOrThrow(), 4)
        @Expect(it.at(10).isNone(), true)
        @Expect(CountingIter([1, 2, 3]).at(0).getOrThrow(), 1)
    }
}
