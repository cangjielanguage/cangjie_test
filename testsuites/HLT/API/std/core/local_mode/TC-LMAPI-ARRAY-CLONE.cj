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
class Test_TC_LMAPI_ARRAY_CLONE {
    // clone copies every slot; writes through the copy stay isolated
    @TestCase
    func cloneIsolatesWrites(): Unit {
        let a: Array<Int64> @local! = Array<Int64>(3, {i => i + 1}) @local!
        let c1: Array<Int64> @local! = a.clone()
        c1[0] = 100
        @Expect(a[0], 1)
        @Expect(c1[0], 100)
    }

    // clone over a range yields a fresh array with the selected slots
    @TestCase
    func cloneRangeCopies(): Unit {
        let a: Array<Int64> @local! = Array<Int64>(3, {i => i + 1}) @local!
        let c2: Array<Int64> @local! = a.clone(0..2)
        @Expect(c2.size, 2)
        @Expect(c2[0], 1)
    }

    // clone on a shared array returns a shared copy, source stays intact
    @TestCase
    func sharedCloneIsolates(): Unit {
        let shared: Array<Int64> @local? = [7, 8, 9]
        let c3: Array<Int64> @local? = shared.clone()
        c3[0] = 70
        @Expect(shared[0], 7)
        @Expect(c3[0], 70)
    }

    // toArray snapshots exclusive and shared arrays alike
    @TestCase
    func toArrayCopies(): Unit {
        let shared: Array<Int64> @local? = [7, 8, 9]
        let ta: Array<Int64> @local? = shared.toArray()
        @Expect(ta.size, 3)
        @Expect(ta[1], 8)
        let a: Array<Int64> @local! = Array<Int64>(3, {i => i + 1}) @local!
        let tb: Array<Int64> @local! = a.toArray()
        @Expect(tb[2], 3)
    }
}
