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

@Test
class TestTreeFlipNav {
    @TestCase
    func emptyTreeOptions(): Unit {
        let ts = TreeSet<Int64>()
        @Expect(ts.first.isNone(), true)
        @Expect(ts.last.isNone(), true)
        @Expect(ts.removeFirst().isNone(), true)
        @Expect(ts.removeLast().isNone(), true)
        let tm = TreeMap<Int64, String>()
        @Expect(tm.first.isNone(), true)
        @Expect(tm.removeFirst().isNone(), true)
    }

    @TestCase
    func firstLastFlipOnInsert(): Unit {
        let ts = TreeSet<Int64>()
        ts.add(5)
        ts.add(3)
        ts.add(4)
        @Expect(ts.first.getOrThrow(), 3)
        ts.add(1)
        @Expect(ts.first.getOrThrow(), 1)
        @Expect(ts.last.getOrThrow(), 5)
        let _ = ts.removeFirst()
        @Expect(ts.first.getOrThrow(), 3)
        ts.add(9)
        @Expect(ts.last.getOrThrow(), 9)
    }

    @TestCase
    func forwardAbsentMarkSemantics(): Unit {
        let ts = TreeSet<Int64>()
        ts.add(5)
        ts.add(3)
        ts.add(4)
        ts.add(1)
        ts.add(9)
        let it1 = ts.forward(5, inclusive: false)
        @Expect(it1.next().getOrThrow(), 9)
        let it2 = ts.forward(0, inclusive: true)
        @Expect(it2.next().getOrThrow(), 1)
        let it3 = ts.forward(100, inclusive: true)
        @Expect(it3.next().isNone(), true)
        let it4 = ts.forward(3, inclusive: true)
        @Expect(it4.next().getOrThrow(), 3)
        let it5 = ts.forward(3, inclusive: false)
        @Expect(it5.next().getOrThrow(), 4)
    }

    @TestCase
    func churnKeepsAscendingOrder(): Unit {
        let big = TreeSet<Int64>()
        var seed: Int64 = 12345
        for (i in 0..1000) {
            seed = (seed * 1103515245 + 12345) % 2147483648
            big.add(seed % 500)
        }
        @Expect(big.size <= 500, true)
        var prev: Int64 = -1
        var asc = true
        var cnt = 0
        for (v in big) {
            if (v <= prev) {
                asc = false
            }
            prev = v
            cnt += 1
        }
        @Expect(asc && cnt == big.size, true)
        for (i in 0..100) {
            let _ = big.remove(i)
        }
        var asc2 = true
        prev = -1
        cnt = 0
        for (v in big) {
            if (v <= prev) {
                asc2 = false
            }
            prev = v
            cnt += 1
        }
        @Expect(asc2 && cnt == big.size, true)
    }

    @TestCase
    func treeMapFirstFlipAndRemoveFirst(): Unit {
        let tm = TreeMap<Int64, String>()
        tm.add(5, "e")
        tm.add(3, "c")
        tm.add(1, "a")
        let (fk, fv) = tm.first.getOrThrow()
        @Expect(fk, 1)
        @Expect(fv, "a")
        tm.add(0, "z")
        let (fk2, _) = tm.first.getOrThrow()
        @Expect(fk2, 0)
        let rm = tm.removeFirst()
        let (rk, rv) = rm.getOrThrow()
        @Expect(rk, 0)
        @Expect(rv, "z")
        @Expect(tm.size, 3)
        let rold = tm.add(3, "cc")
        @Expect(rold.getOrThrow(), "c")
    }

    @TestCase
    func keysViewAscending(): Unit {
        let tm = TreeMap<Int64, String>()
        tm.add(5, "e")
        tm.add(3, "c")
        tm.add(1, "a")
        let ks = tm.keys()
        @Expect(ks.size, 3)
        var lastK: Int64 = -1
        var kAsc = true
        for (k in ks) {
            if (k <= lastK) {
                kAsc = false
            }
            lastK = k
        }
        @Expect(kAsc, true)
    }
}
