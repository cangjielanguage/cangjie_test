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
class Test_TC_LMAPI_ALIST_INIT_ELEM {
    // add appends and subscript write replaces in place
    @TestCase
    func addAndSubscriptWrite(): Unit {
        let l0: ArrayList<Int64> @local! = ArrayList<Int64>() @local!
        l0.add(1)
        l0.add(2)
        l0.add(3)
        @Expect(l0.size, 3)
        l0[0] = 42
        @Expect(l0[0], 42)
    }

    // capacity, mapped-count and array-backed init variants
    @TestCase
    func initVariants(): Unit {
        let l1: ArrayList<Int64> @local! = ArrayList<Int64>(10) @local!
        @Expect(l1.isEmpty(), true)
        let l2: ArrayList<Int64> @local! =
            ArrayList<Int64>(3, { i: Int64 => i * 10 }) @local!
        @Expect(l2[2], 20)
        let arr: Array<Int64> @local! = [7, 8]
        let l3: ArrayList<Int64> @local! = ArrayList<Int64>(arr) @local!
        @Expect(l3.size == 2 && l3[1] == 8)
        let l4: ArrayList<Int64> @local? =
            ArrayList<Int64>(2, { i: Int64 => i + 1 }) @local?
        @Expect(l4.size == 2 && l4[1] == 2)
    }

    // get, first and last cover hit and miss paths
    @TestCase
    func getAndEndQueries(): Unit {
        let l0: ArrayList<Int64> @local! = ArrayList<Int64>() @local!
        l0.add(1)
        l0.add(2)
        @Expect(l0.get(1).isSome(), true)
        @Expect(l0.get(99).isNone(), true)
        @Expect(l0.first.isSome(), true)
        @Expect(l0.last.isSome(), true)
        let empty: ArrayList<Int64> @local! = ArrayList<Int64>() @local!
        @Expect(empty.first.isNone(), true)
    }

    // remove by position and range, insert, bulk add and clear
    @TestCase
    func removeInsertBulk(): Unit {
        let l0: ArrayList<Int64> @local! = ArrayList<Int64>() @local!
        l0.add(1)
        l0.add(2)
        l0.add(3)
        let gone: Int64 = l0.remove(at: 1)
        @Expect(gone, 2)
        let arr: Array<Int64> @local! = [7, 8]
        let l3: ArrayList<Int64> @local! = ArrayList<Int64>(arr) @local!
        l3.remove(0..2)
        @Expect(l3.isEmpty(), true)
        let l2: ArrayList<Int64> @local! =
            ArrayList<Int64>(3, { i: Int64 => i * 10 }) @local!
        l2.add(5, at: 0)
        @Expect(l2[0], 5)
        let more: Array<Int64> @local! = [100, 200]
        l2.add(all: more)
        @Expect(l2.size, 6)
        l2.removeIf({x => x >= 100})
        @Expect(l2.size, 4)
        l2.clear()
        @Expect(l2.isEmpty(), true)
    }
}
