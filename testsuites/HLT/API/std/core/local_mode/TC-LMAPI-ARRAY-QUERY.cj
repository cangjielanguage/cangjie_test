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
class Test_TC_LMAPI_ARRAY_QUERY {
    // size and emptiness report over the shared array
    @TestCase
    func sizeAndEmptyQueries(): Unit {
        let v: Array<Int64> @local? = [3, 1, 2]
        @Expect(v.size, 3)
        @Expect(v.isEmpty(), false)
    }

    // subscript write and fill reshape the slots in place
    @TestCase
    func subscriptAndFill(): Unit {
        let v: Array<Int64> @local? = [3, 1, 2]
        v[0] = 30
        @Expect(v[0], 30)
        v.fill(6)
        @Expect(v[2], 6)
    }

    // reverse, swap and copyTo reorder and replicate contents
    @TestCase
    func reverseSwapCopy(): Unit {
        let v: Array<Int64> @local? = [3, 1, 2]
        v.fill(6)
        v.reverse()
        @Expect(v[0] == 6 && v[2] == 6)
        v.swap(0, 1)
        @Expect(v[1], 6)
        let w: Array<Int64> @local? = [0, 0, 0]
        v.copyTo(w)
        @Expect(w[2], 6)
    }

    // indexOf and lastIndexOf locate the filled slots
    @TestCase
    func indexOfQueries(): Unit {
        let v: Array<Int64> @local? = [3, 1, 2]
        v.fill(6)
        let firstHit = match (v.indexOf(6, 0)) { case Some(i) => i == 0; case None => false }
        @Expect(firstHit, true)
        let lastHit = match (v.lastIndexOf(6, 2)) { case Some(i) => i == 2; case None => false }
        @Expect(lastHit, true)
    }

    // toString renders the array text with the current contents
    @TestCase
    func toStringContainsContent(): Unit {
        let v: Array<Int64> @local? = [3, 1, 2]
        let s = v.toString()
        @Expect(s.contains("3"), true)
    }
}
