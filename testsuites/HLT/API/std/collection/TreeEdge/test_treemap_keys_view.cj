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
class TestTreemapKeysView {
    @TestCase
    func keysViewFailFastOnAdd(): Unit {
        let tm = TreeMap<Int64, Int64>()
        for (i in 1..7) { tm.add(i, i) }
        var threw = false
        var c = 0
        try {
            for (k in tm.keys()) {
                c += 1
                if (c == 2) { tm.add(99, 99) }
            }
        } catch (e: ConcurrentModificationException) {
            threw = true
        }
        @Expect(threw, true)
    }

    @TestCase
    func keysViewAfterClearEmpty(): Unit {
        let tm = TreeMap<Int64, Int64>()
        for (i in 1..7) { tm.add(i, i) }
        tm.clear()
        var c = 0
        for (_k in tm.keys()) { c += 1 }
        @Expect(c, 0)
    }
}
