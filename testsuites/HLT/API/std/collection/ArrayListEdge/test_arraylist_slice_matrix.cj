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
class TestArrayListSliceMatrix {
    @TestCase
    func sliceBasicHalfOpen(): Unit {
        let a = ArrayList<Int64>([1, 2, 3, 4, 5])
        @Expect(a.slice(1..3), ArrayList<Int64>([2, 3]))
        @Expect(a.slice(3..3), ArrayList<Int64>([]))
        @Expect(a.slice(0..0), ArrayList<Int64>([]))
        @Expect(a.slice(0..5), ArrayList<Int64>([1, 2, 3, 4, 5]))
    }

    @TestCase
    func sliceOpenRangeConstructorClamped(): Unit {
        let a = ArrayList<Int64>([1, 2, 3, 4, 5])
        let rOpenEnd = Range<Int64>(2, 0, 1, true, false, false)
        let rOpenStart = Range<Int64>(0, 3, 1, false, true, false)
        let rOpenBoth = Range<Int64>(0, 0, 1, false, false, false)
        @Expect(a.slice(rOpenEnd), ArrayList<Int64>([3, 4, 5]))
        @Expect(a.slice(rOpenStart), ArrayList<Int64>([1, 2, 3]))
        @Expect(a.slice(rOpenBoth), ArrayList<Int64>([1, 2, 3, 4, 5]))
    }

    @TestCase
    func sliceNonUnitStepRejected(): Unit {
        let a = ArrayList<Int64>([1, 2, 3, 4, 5])
        let e1 = @AssertThrows[IllegalArgumentException](a.slice(1..5 : 2))
        @Expect(e1.message.contains("step must be 1"), true)
        let e2 = @AssertThrows[IllegalArgumentException](a.slice(4..0 : -1))
        @Expect(e2.message.contains("Invalid step"), true)
    }

    @TestCase
    func sliceOutOfBoundsThrows(): Unit {
        let a = ArrayList<Int64>([1, 2, 3, 4, 5])
        let e1 = @AssertThrows[IndexOutOfBoundsException](a.slice(0..10))
        @Expect(e1.message.contains("greater than size"), true)
        let e2 = @AssertThrows[IndexOutOfBoundsException](a.slice(-1..3))
        @Expect(e2.message.contains("less than 0"), true)
        let e3 = @AssertThrows[IndexOutOfBoundsException](a.slice(6..6))
        @Expect(e3.message.contains("greater than size"), true)
    }

    @TestCase
    func sliceEndLessThanStartThrows(): Unit {
        let a = ArrayList<Int64>([1, 2, 3, 4, 5])
        let e = @AssertThrows[IndexOutOfBoundsException](a.slice(3..1))
        @Expect(e.message.contains("greater than end"), true)
    }

    @TestCase
    func sliceEmptyBoundaryOk(): Unit {
        let e = ArrayList<Int64>()
        @Expect(e.slice(0..0), ArrayList<Int64>([]))
    }

    @TestCase
    func sliceIndependentCopy(): Unit {
        let src = ArrayList<Int64>([1, 2, 3, 4, 5])
        let sl = src.slice(1..3)
        sl[0] = 100
        sl.add(99)
        @Expect(src, ArrayList<Int64>([1, 2, 3, 4, 5]))
        @Expect(sl, ArrayList<Int64>([100, 3, 99]))
    }

    @TestCase
    func sliceLargeMiddle(): Unit {
        let big = ArrayList<Int64>()
        for (i in 0..2000) {
            big.add(i)
        }
        @Expect(big.slice(1500..1510), ArrayList<Int64>([1500, 1501, 1502, 1503, 1504, 1505, 1506, 1507, 1508, 1509]))
    }
}
