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

func removeRangeIterConsistent(a: ArrayList<Int64>): Bool {
    let arr = a.toArray()
    if (arr.size != a.size) {
        return false
    }
    let it = a.iterator()
    for (x in arr) {
        let n = it.next()
        if (n.isNone() || n.getOrThrow() != x) {
            return false
        }
    }
    return it.next().isNone()
}

@Test
class TestArrayListRemoveRange {
    @TestCase
    func removeHalfOpenBasic(): Unit {
        let a = ArrayList<Int64>([0, 1, 2, 3, 4, 5, 6, 7, 8, 9])
        a.remove(0..3)
        @Expect(a, ArrayList<Int64>([3, 4, 5, 6, 7, 8, 9]))
        @Assert(removeRangeIterConsistent(a))
    }

    @TestCase
    func removeMidEmptyRangeNoop(): Unit {
        let b = ArrayList<Int64>([0, 1, 2, 3, 4])
        b.remove(3..3)
        @Expect(b, ArrayList<Int64>([0, 1, 2, 3, 4]))
    }

    @TestCase
    func removeWholeRange(): Unit {
        let c = ArrayList<Int64>([0, 1, 2, 3, 4])
        c.remove(0..5)
        @Expect(c, ArrayList<Int64>([]))
    }

    @TestCase
    func removeReversedRangeThrows(): Unit {
        let d = ArrayList<Int64>([0, 1, 2, 3, 4])
        let ex = @AssertThrows[IndexOutOfBoundsException](d.remove(3..1))
        @Expect(ex.message.contains("greater than end"), true)
    }

    @TestCase
    func removeStepRangeRejected(): Unit {
        let e = ArrayList<Int64>([0, 1, 2, 3, 4])
        let ex = @AssertThrows[IllegalArgumentException](e.remove(0..5 : 2))
        @Expect(ex.message.contains("Invalid step value"), true)
    }

    @TestCase
    func removeBeyondBoundsThrows(): Unit {
        let f = ArrayList<Int64>([0, 1, 2, 3, 4])
        let ex = @AssertThrows[IndexOutOfBoundsException](f.remove(0..100))
        @Expect(ex.message.contains("Invalid range"), true)
    }

    @TestCase
    func removeNegativeStartThrows(): Unit {
        let g = ArrayList<Int64>([0, 1, 2, 3, 4])
        let ex = @AssertThrows[IndexOutOfBoundsException](g.remove(-2..2))
        @Expect(ex.message.contains("Invalid range"), true)
    }

    @TestCase
    func removeEndLessThanStartThrows(): Unit {
        let h = ArrayList<Int64>([0, 1, 2, 3, 4])
        let ex = @AssertThrows[IndexOutOfBoundsException](h.remove(2..1))
        @Expect(ex.message.contains("greater than end"), true)
    }

    @TestCase
    func removeWholeThenReuse(): Unit {
        let i2 = ArrayList<Int64>([0, 1, 2, 3, 4])
        i2.remove(0..5)
        i2.add(9)
        @Expect(i2, ArrayList<Int64>([9]))
        @Assert(removeRangeIterConsistent(i2))
    }

    @TestCase
    func removeTwoRanges(): Unit {
        let j = ArrayList<Int64>()
        for (i in 0..100) {
            j.add(i)
        }
        j.remove(10..20)
        j.remove(30..40)
        @Expect(j.size, 80)
        @Assert(removeRangeIterConsistent(j))
    }
}
