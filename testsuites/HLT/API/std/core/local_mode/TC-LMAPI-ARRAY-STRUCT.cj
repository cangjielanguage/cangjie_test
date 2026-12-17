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
class Test_TC_LMAPI_ARRAY_STRUCT {
    // fill rewrites every slot and reverse flips the order in place
    @TestCase
    func fillAndReverse(): Unit {
        let a: Array<Int64> @local! = Array<Int64>(3, repeat: 1) @local!
        a.fill(5)
        @Expect(a[0] == 5 && a[2] == 5)
        let b: Array<Int64> @local! = Array<Int64>(3, {i => i}) @local!
        b.reverse()
        @Expect(b[0] == 2 && b[2] == 0)
    }

    // swap exchanges slots and copyTo replicates into a wider target
    @TestCase
    func swapAndCopyTo(): Unit {
        let b: Array<Int64> @local! = Array<Int64>(3, {i => i}) @local!
        b.reverse()
        b.swap(0, 2)
        @Expect(b[0] == 0 && b[2] == 2)
        let dst: Array<Int64> @local! = Array<Int64>(4, repeat: 0) @local!
        b.copyTo(dst)
        @Expect(dst[0] == 0 && dst[2] == 2)
    }

    // concat builds a fresh array and splitAt cuts it at the pivot
    @TestCase
    func concatAndSplit(): Unit {
        let a: Array<Int64> @local! = Array<Int64>(3, repeat: 1) @local!
        a.fill(5)
        let b: Array<Int64> @local! = Array<Int64>(3, {i => i}) @local!
        b.reverse()
        b.swap(0, 2)
        let c = a.concat(b)
        @Expect(c.size, 6)
        @Expect(c[0] == 5 && c[3] == 0)
        let (l, r) = b.splitAt(1)
        @Expect(l.size, 1)
        @Expect(r.size, 2)
        @Expect(r[0], 1)
    }
}
