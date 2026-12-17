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

import std.unittest.*
import std.unittest.common.*
import std.unittest.testmacro.*

@Test
class Test_TC_LMAPI_ARRAY_ELEM {
    // first and last wrap the boundary slots in Some
    @TestCase
    func firstLastHits(): Unit {
        let a: Array<Int64> @local! = Array<Int64>(4, {i => i * 10}) @local!
        @Expect(a.first.isSome(), true)
        @Expect(a.last.isSome(), true)
    }

    // get returns the slot in range and None past the end
    @TestCase
    func getInRangeAndOob(): Unit {
        let a: Array<Int64> @local! = Array<Int64>(4, {i => i * 10}) @local!
        let g2 = a.get(2)
        let g2v = match (g2) { case Some(x) => x; case None => -1 }
        @Expect(g2v, 20)
        let oob = a.size
        @Expect(a.get(oob).isNone(), true)
    }

    // subscript read and slice/range views expose the same contents
    @TestCase
    func indexAndSlice(): Unit {
        let a: Array<Int64> @local! = Array<Int64>(4, {i => i * 10}) @local!
        @Expect(a[1], 10)
        let s = a.slice(1, 2)
        @Expect(s.size, 2)
        @Expect(s[0], 10)
        @Expect(s[1], 20)
        let r = a[1..3]
        @Expect(r.size, 2)
        @Expect(r[0], 10)
    }

    // single-slot and range subscript writes land in the backing storage
    @TestCase
    func subscriptWriteForms(): Unit {
        let w: Array<Int64> @local! = Array<Int64>(3, repeat: 0) @local!
        w[0] = 41
        w[1] = 42
        @Expect(w[0] + w[1], 83)
        w[0..2] = [9, 9]
        @Expect(w[0], 9)
        @Expect(w[1], 9)
    }
}
