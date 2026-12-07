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

func byAbsThenTag(x: (Int64, Int64), y: (Int64, Int64)): Ordering {
    let (xk, xt) = x
    let (yk, yt) = y
    let ax = if (xk < 0) {
        -xk
    } else {
        xk
    }
    let ay = if (yk < 0) {
        -yk
    } else {
        yk
    }
    if (ax < ay) {
        return Ordering.LT
    }
    if (ax > ay) {
        return Ordering.GT
    }
    if (xt < yt) {
        return Ordering.LT
    }
    if (xt > yt) {
        return Ordering.GT
    }
    return Ordering.EQ
}

func byKeyPure(x: (Int64, Int64), y: (Int64, Int64)): Ordering {
    let (xk, xt) = x
    let (yk, yt) = y
    if (xk < yk) {
        return Ordering.LT
    }
    if (xk > yk) {
        return Ordering.GT
    }
    let _ = xt
    let _ = yt
    return Ordering.EQ
}

func tupleListStr(l: ArrayList<(Int64, Int64)>): String {
    var out = "["
    for (kv in l) {
        let (k, v) = kv
        out = out + "(${k},${v})"
    }
    return out + "]"
}

@Test
class TestArrayListSortEdge {
    @TestCase
    func sortAscDescDuplicates(): Unit {
        let a = ArrayList<Int64>([3, 1, 2])
        a.sort()
        @Expect(a, ArrayList<Int64>([1, 2, 3]))
        a.sortDescending()
        @Expect(a, ArrayList<Int64>([3, 2, 1]))
        let d = ArrayList<Int64>([2, 2, 1, 1, 3])
        d.sort()
        @Expect(d, ArrayList<Int64>([1, 1, 2, 2, 3]))
    }

    @TestCase
    func sortFloat(): Unit {
        let f = ArrayList<Float64>([3.0, 1.0, 2.0])
        f.sort()
        @Expect(f, ArrayList<Float64>([1.0, 2.0, 3.0]))
    }

    @TestCase
    func sortWithNaNDoesNotCrashAndSinksNaN(): Unit {
        let fn = ArrayList<Float64>([1.0, Float64.NaN, 0.0])
        fn.sort()
        @Expect(fn[0], 0.0)
        @Expect(fn[1], 1.0)
        @Expect(fn[2] != fn[2], true)
    }

    @TestCase
    func sortByStableKeepsEqualKeyOrder(): Unit {
        let p2 = ArrayList<(Int64, Int64)>([(2, 1), (1, 2), (2, 2), (1, 1)])
        p2.sortBy(stable: true, comparator: byKeyPure)
        let (a0, b0) = p2[0]
        let (a1, b1) = p2[1]
        let (a2, b2) = p2[2]
        let (a3, b3) = p2[3]
        @Expect(a0 == 1 && b0 == 2, true)
        @Expect(a1 == 1 && b1 == 1, true)
        @Expect(a2 == 2 && b2 == 1, true)
        @Expect(a3 == 2 && b3 == 2, true)
    }

    @TestCase
    func sortByUnstableStillSortedByKey(): Unit {
        let p4 = ArrayList<(Int64, Int64)>([(2, 1), (1, 2), (2, 2), (1, 1)])
        p4.sortBy(stable: false, comparator: byKeyPure)
        var sorted = true
        for (i in 1..4) {
            let (pk, _) = p4[i - 1]
            let (qk, _) = p4[i]
            if (pk > qk) {
                sorted = false
            }
        }
        @Expect(sorted, true)
    }

    @TestCase
    func sortByCustomComparatorTotalOrder(): Unit {
        let p3 = ArrayList<(Int64, Int64)>([(-1, 3), (2, 1), (-2, 2), (0, 4), (1, 5)])
        p3.sortBy(comparator: byAbsThenTag)
        let want3 = [(0, 4), (-1, 3), (1, 5), (2, 1), (-2, 2)]
        var ok = p3.size == want3.size
        for (i in 0..p3.size) {
            if (p3[i] != want3[i]) {
                ok = false
            }
        }
        @Expect(ok, true)
        @Expect(tupleListStr(p3), "[(0,4)(-1,3)(1,5)(2,1)(-2,2)]")
    }

    @TestCase
    func sortThousandWithDuplicates(): Unit {
        let big = ArrayList<Int64>()
        var seed: Int64 = 987654321
        for (i in 0..1000) {
            seed = (seed * 1103515245 + 12345) % 2147483648
            big.add(seed % 100)
        }
        big.sort()
        var sorted = true
        for (i in 1..1000) {
            if (big[i - 1] > big[i]) {
                sorted = false
            }
        }
        @Expect(sorted, true)
    }

    @TestCase
    func sortReversedInput(): Unit {
        let rev = ArrayList<Int64>()
        for (i in 0..1000) {
            rev.add(999 - i)
        }
        rev.sort()
        var ascOk = true
        for (i in 0..1000) {
            if (rev[i] != i) {
                ascOk = false
            }
        }
        @Expect(ascOk, true)
    }

    @TestCase
    func sortEmpty(): Unit {
        let empty = ArrayList<Int64>()
        empty.sort()
        @Expect(empty.isEmpty(), true)
    }
}
