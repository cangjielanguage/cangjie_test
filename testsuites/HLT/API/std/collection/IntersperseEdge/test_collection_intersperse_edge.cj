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
class TestCollectionIntersperseEdge {
    @TestCase
    func liEmptyIntersperseClean(): Unit {
        let ll = LinkedList<Int64>()
        let r = ll.intersperse(9)
        @Expect(r.size, 0)
    }

    @TestCase
    func liEmptyStringIntersperseClean(): Unit {
        let ll = LinkedList<String>()
        let r = ll.intersperse("X")
        @Expect(r.size, 0)
    }

    @TestCase
    func liIntersperseNonEmpty(): Unit {
        let ll = LinkedList<Int64>([1, 2, 3])
        let r = ll.intersperse(9)
        let got = ArrayList<Int64>()
        for (x in r) { got.add(x) }
        @Expect(got, ArrayList<Int64>([1, 9, 2, 9, 3]))
    }

    @TestCase
    func liIntersperseSingle(): Unit {
        let ll = LinkedList<Int64>([7])
        let r = ll.intersperse(9)
        let got = ArrayList<Int64>()
        for (x in r) { got.add(x) }
        @Expect(got, ArrayList<Int64>([7]))
    }

    @TestCase
    func liIntersperseEvenCount(): Unit {
        let ll = LinkedList<Int64>([1, 2, 3, 4])
        let r = ll.intersperse(0)
        let got = ArrayList<Int64>()
        for (x in r) { got.add(x) }
        @Expect(got, ArrayList<Int64>([1, 0, 2, 0, 3, 0, 4]))
    }

    @TestCase
    func alEmptyIntersperseAfterReserve(): Unit {
        let al = ArrayList<Int64>()
        al.reserve(4)
        let r = al.intersperse(9)
        @Expect(r.size, 0)
    }
}
