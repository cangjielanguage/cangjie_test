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

class Seq <: Iterable<Int64> {
    let items: Array<Int64>
    init(items: Array<Int64>) { this.items = items }
    public func iterator(): Iterator<Int64> {
        return ArrayIterator<Int64>(this.items)
    }
}

@Test
class TestIteratorContract {
    @TestCase
    func exhaustionIdempotent(): Unit {
        let it = ArrayIterator<Int64>([1, 2, 3])
        @Expect(it.next().getOrThrow(), 1)
        @Expect(it.next().getOrThrow(), 2)
        @Expect(it.next().getOrThrow(), 3)
        @Expect(it.next().isNone(), true)
        @Expect(it.next().isNone(), true)
        let emptyIt = ArrayIterator<Int64>(Array<Int64>(0, { i => 0 }))
        @Expect(emptyIt.next().isNone(), true)
        let rit = (1..4).iterator()
        @Expect(rit.next().getOrThrow(), 1)
        @Expect(rit.next().getOrThrow(), 2)
        @Expect(rit.next().getOrThrow(), 3)
        @Expect(rit.next().isNone(), true)
    }

    @TestCase
    func mutationVisibleThroughIterator(): Unit {
        let base = [10, 20, 30]
        let alias = base
        let it = ArrayIterator<Int64>(base)
        it.next()
        alias[1] = 999
        @Expect(it.next().getOrThrow(), 999)
    }

    @TestCase
    func iteratorAssignSharesCursor(): Unit {
        let it2 = ArrayIterator<Int64>([1, 2, 3])
        let it3 = it2
        it3.next()
        @Expect(it2.next().getOrThrow(), 2)
    }

    @TestCase
    func forInFreshIteratorPerLoop(): Unit {
        let src = [1, 2, 3]
        var sum = 0
        for (x in src) { sum += x }
        @Expect(sum, 6)
        src[0] = 100
        var sum2 = 0
        for (x in src) { sum2 += x }
        @Expect(sum2, 105)
    }

    @TestCase
    func customIterableReiterable(): Unit {
        let s = Seq([7, 8, 9])
        var total = 0
        for (x in s) { total += x }
        @Expect(total, 24)
        var total2 = 0
        for (x in s) { total2 += x }
        @Expect(total2, 24)
    }

    @TestCase
    func bigIteration(): Unit {
        let big = Array<Int64>(1000, { i => i })
        var bigSum = 0
        for (x in big) { bigSum += x }
        @Expect(bigSum, 499500)
    }
}
