/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */
// EXEC: %compiler %cmp_opt -o %n.%suffix %f --test
// EXEC: %run %run_opt %n.%suffix %run_args

import std.collection.*

// Regression for issue #1423: the plain (non-local) rangeSlice validated the
// closed-range end with `>` instead of `>=`, so slice(0..=size) / operator[]
// (0..=size) let the end slide to size+1 and produced a result list holding
// one extra uninitialized garbage slot (e.g. [1, 2, 3, 0] for a size-3 list).
// The local/exclave rangeSlice paths already rejected it via
// validatedListSliceBounds, and remove(range) rejected the same shape — the
// plain path now matches them (message aligned with validatedSliceEnd).

@Test
class ArrayListSliceClosedEndTest {
    // slice(0..=size) must throw IOOBE instead of returning a garbage slot
    @TestCase
    func sliceClosedEndEqualToSizeThrows(): Unit {
        let a = ArrayList<Int64>()
        a.add(1); a.add(2); a.add(3)
        try {
            let s = a.slice(0..=3)
            @Assert(false)
        } catch (e: IndexOutOfBoundsException) {
            @Expect(e.message, "Closed range end '3' is greater than or equal to size '3'.")
        }
    }

    // operator[] shares rangeSlice with slice — same input must throw too
    @TestCase
    func operatorIndexClosedEndEqualToSizeThrows(): Unit {
        let a = ArrayList<Int64>()
        a.add(1); a.add(2); a.add(3)
        try {
            let s = a[0..=3]
            @Assert(false)
        } catch (e: IndexOutOfBoundsException) {
            @Expect(e.message, "Closed range end '3' is greater than or equal to size '3'.")
        }
    }

    // other out-of-bounds shapes of the closed end
    @TestCase
    func sliceClosedEndBeyondSizeThrows(): Unit {
        let a = ArrayList<Int64>()
        a.add(1); a.add(2); a.add(3)
        try {
            a.slice(0..=5)
            @Assert(false)
        } catch (e: IndexOutOfBoundsException) {
            @Expect(e.message, "Closed range end '5' is greater than or equal to size '3'.")
        }
        // empty list: closed end 0 is already out of bounds
        let b = ArrayList<Int64>()
        try {
            b.slice(0..=0)
            @Assert(false)
        } catch (e: IndexOutOfBoundsException) {
            @Expect(e.message, "Closed range end '0' is greater than or equal to size '0'.")
        }
    }

    // remove(range) already rejected the same shape correctly — guard against
    // regressions of the existing correct path
    @TestCase
    func removeClosedEndEqualToSizeThrows(): Unit {
        let a = ArrayList<Int64>()
        a.add(1); a.add(2); a.add(3)
        try {
            a.remove(0..=3)
            @Assert(false)
        } catch (e: IndexOutOfBoundsException) {
            @Expect(e.message, "Invalid range: start '0', end '4', size '3'.")
        }
    }

    // legal closed ranges keep working unchanged
    @TestCase
    func legalClosedRangesRegression(): Unit {
        let a = ArrayList<Int64>()
        a.add(1); a.add(2); a.add(3)
        // closed end == size-1 covers the whole list
        @Expect(a.slice(0..=2).toString(), "[1, 2, 3]")
        @Expect(a[0..=2].toString(), "[1, 2, 3]")
        // partial closed range
        @Expect(a.slice(1..=1).toString(), "[2]")
        // open range end == size is legal (exclusive end)
        @Expect(a.slice(0..3).toString(), "[1, 2, 3]")
        let whole: Range<Int64> = Range<Int64>(0, 3, 1, true, false, false)
        @Expect(a.slice(whole).toString(), "[1, 2, 3]")
        let fromOne: Range<Int64> = Range<Int64>(1, 3, 1, true, false, false)
        @Expect(a.slice(fromOne).toString(), "[2, 3]")
    }
}
