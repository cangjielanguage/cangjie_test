/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC: %compiler %cmp_opt --experimental --enable-local-mode -o %output %f --mock=off %cmp_utest_opt
// RUN-EXEC: %run %run_opt %output %run_utest_opt %run_args

import std.collection.*
import std.unittest.*
import std.unittest.common.*
import std.unittest.testmacro.*

@Test
class Test_TC_LMAPI_ALIST_QUERY {
    // the iterator drains the mapped slots in order
    @TestCase
    func sizeAndIterator(): Unit {
        let list: ArrayList<Int64> @local! =
            ArrayList<Int64>(3, { i: Int64 => i * 2 }) @local!
        @Expect(list.size, 3)
        @Expect(list.isEmpty(), false)
        let it: Iterator<Int64> @local! = list.iterator()
        let hitFirst = match (it.next()) { case Some(v) => v == 0; case None => false }
        @Expect(hitFirst, true)
        let hitSecond = match (it.next()) { case Some(v) => v == 2; case None => false }
        @Expect(hitSecond, true)
    }

    // toArray snapshots and clone isolates later writes
    @TestCase
    func toArrayAndClone(): Unit {
        let list: ArrayList<Int64> @local! =
            ArrayList<Int64>(3, { i: Int64 => i * 2 }) @local!
        let ta: Array<Int64> @local! = list.toArray()
        @Expect(ta.size == 3 && ta[2] == 4)
        let c: ArrayList<Int64> @local! = list.clone()
        c[0] = 99
        @Expect(list[0] == 0 && c[0] == 99)
    }

    // structural equality compares element-wise against a same-shape list
    @TestCase
    func equalityAgainstSameShape(): Unit {
        let list: ArrayList<Int64> @local! =
            ArrayList<Int64>(3, { i: Int64 => i * 2 }) @local!
        let c: ArrayList<Int64> @local! = list.clone()
        c[0] = 99
        let same: ArrayList<Int64> @local! =
            ArrayList<Int64>(3, { i: Int64 => i * 2 }) @local!
        @Expect(list[0] == same[0] && list[2] == same[2])
        @Expect(list[0] != c[0], true)
    }

    // zip pairs positions and enumerate pairs indices
    @TestCase
    func zipAndEnumerate(): Unit {
        let list: ArrayList<Int64> @local! =
            ArrayList<Int64>(3, { i: Int64 => i * 2 }) @local!
        let other: ArrayList<Int64> @local! =
            ArrayList<Int64>(2, { i: Int64 => i * 10 }) @local!
        let z = list.zip(other)
        @Expect(z.size, 2)
        var zsum = 0
        for ((a, b) in z) { zsum += a + b }
        @Expect(zsum, 12)
        let e = list.enumerate()
        @Expect(e.size, 3)
        var esum = 0
        for ((idx, v) in e) { esum += idx + v }
        @Expect(esum, 9)
    }
}
