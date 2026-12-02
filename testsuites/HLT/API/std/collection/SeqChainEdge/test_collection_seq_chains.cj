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

var touchCount = 0

func countingPred(x: Int64): Bool {
    touchCount += 1
    return x < 10
}

func doubleIt(x: Int64): Int64 {
    touchCount += 1
    return x * 2
}

@Test
class TestCollectionSeqChains {
    @TestCase
    func twoIteratorsIndependent(): Unit {
        let al = ArrayList<Int64>()
        for (i in 1..101) { al.add(i) }
        let it1 = al.iterator()
        let it2 = al.iterator()
        @Expect(it1.next().getOrThrow(), 1)
        @Expect(it2.next().getOrThrow(), 1)
        @Expect(it2.next().getOrThrow(), 2)
    }

    @TestCase
    func chainLazyTake2(): Unit {
        let big = ArrayList<Int64>()
        for (i in 1..201) { big.add(i) }
        touchCount = 0
        let chain = big.iterator().filter(countingPred).take(2)
        var n = 0
        while (n < 10) {
            let o = chain.next()
            if (o.isNone()) { break }
            n += 1
        }
        @Expect(n, 2)
        @Expect(touchCount <= 3, true)
    }

    @TestCase
    func chainMapFilterTake3(): Unit {
        let big = ArrayList<Int64>()
        for (i in 1..201) { big.add(i) }
        touchCount = 0
        let chain = big.iterator().map(doubleIt).filter({ x => x > 10 }).take(3)
        var n = 0
        while (n < 10) {
            let o = chain.next()
            if (o.isNone()) { break }
            n += 1
        }
        @Expect(n, 3)
        @Expect(touchCount <= 16, true)
    }

    @TestCase
    func llIteratorContinue(): Unit {
        let ll = LinkedList<Int64>([1, 2, 3])
        let li = ll.iterator()
        let _ = li.next()
        let _ = li.next()
        @Expect(li.next().getOrThrow(), 3)
        @Expect(li.next().isNone(), true)
    }

    @TestCase
    func exhaustedStable(): Unit {
        let ex = ArrayList<Int64>([9]).iterator()
        let _ = ex.next()
        @Expect(ex.next().isNone(), true)
        @Expect(ex.next().isNone(), true)
    }

    @TestCase
    func mapTwoIteratorsIndependent(): Unit {
        let m = HashMap<String, Int64>()
        m.add("a", 1)
        m.add("b", 2)
        let mi1 = m.iterator()
        let mi2 = m.iterator()
        let _ = mi1.next()
        @Expect(mi2.next().isSome(), true)
    }

    @TestCase
    func chunkedHandroll(): Unit {
        let al2 = ArrayList<Int64>([1, 2, 3, 4, 5])
        let chunks = ArrayList<Int64>()
        var start = 0
        while (start < al2.size) {
            let end = if (start + 2 < al2.size) { start + 2 } else { al2.size }
            let piece = al2.slice(start..end)
            var sum = 0
            for (x in piece) { sum += x }
            chunks.add(sum)
            start = end
        }
        @Expect(chunks, ArrayList<Int64>([3, 7, 5]))
    }

    @TestCase
    func windowedHandroll(): Unit {
        let al2 = ArrayList<Int64>([1, 2, 3, 4, 5])
        let windows = ArrayList<Int64>()
        for (i in 0..al2.size - 1) {
            let hi = if (i + 2 < al2.size) { i + 2 } else { al2.size }
            if (hi - i == 2) {
                let w = al2.slice(i..hi)
                windows.add(w.get(0).getOrThrow() * 10 + w.get(1).getOrThrow())
            }
        }
        @Expect(windows, ArrayList<Int64>([12, 23, 34, 45]))
    }

    @TestCase
    func sortedCloneIsolated(): Unit {
        let arr = ArrayList<Int64>([3, 1, 2])
        let st = arr.clone()
        st.sortBy(stable: true, comparator: { x, y => if (x < y) { Ordering.LT } else if (x > y) { Ordering.GT } else { Ordering.EQ } })
        @Expect(arr, ArrayList<Int64>([3, 1, 2]))
        @Expect(st, ArrayList<Int64>([1, 2, 3]))
    }
}
