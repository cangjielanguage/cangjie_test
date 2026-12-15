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

import std.runtime.*
import std.collection.*
import std.unittest.*
import std.unittest.common.*
import std.unittest.testmacro.*

// add/remove loops on an ArrayList inside a local region do not trigger GC:
// construction, add and remove all complete in the same local region, and the
// reserved capacity avoids a mid-loop grow.
// note: only the @local! receiver provides the add/remove overloads, so the
// exclusive receiver is used; the @local? empty constructor of
// ArrayList<Int64>() exists but takes no part in this add/remove loop.
exclave func runLocalList(): ArrayList<Int64> @local! {
    let list: ArrayList<Int64> @local! = ArrayList<Int64>(1024) @local!
    for (i in 0..512) {
        list.add(i)
    }
    for (_ in 0..256) {
        list.remove(at: 0)
    }
    list
}

@Test
class Test_h03_arraylist_addremove {
    // h03: a 512-add/256-remove loop on ArrayList<Int64> @local! allocates no
    // heap object, so the GC count moves by at most one and the surviving
    // payload is exact
    @TestCase
    func addRemoveLoopGcTolerance(): Unit {
        GC(heavy: true)
        let before = getGCCount()
        let list = runLocalList()
        let after = getGCCount()
        @Expect(after - before <= 1, true)
        @Expect(list.size == 256, true)
        @Expect(list[0] == 256, true)
        @Expect(list[255] == 511, true)
    }
}
