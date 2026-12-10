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

class AntiKey <: Comparable<AntiKey> {
    let tag: Int64
    init(tag: Int64) { this.tag = tag }
    public func compare(that: AntiKey): Ordering { return Ordering.GT }
}

@Test
class TestIssue29RedPin {
    @TestCase
    func issue29TreeSetReachable(): Unit {
        let ts = TreeSet<AntiKey>()
        for (t in [1, 2, 3, 4]) { ts.add(AntiKey(t)) }
        var found = 0
        for (t in [1, 2, 3, 4]) {
            if (ts.contains(AntiKey(t))) { found += 1 }
        }
        @Expect(ts.size, 4)
        @Expect(found, 4)
    }

    @TestCase
    func issue29TreeMapGetRemovable(): Unit {
        let tm = TreeMap<AntiKey, Int64>()
        for (t in [1, 2, 3, 4]) { tm.add(AntiKey(t), t) }
        var got = 0
        for (t in [1, 2, 3, 4]) {
            if (tm.get(AntiKey(t)).isSome()) { got += 1 }
        }
        let removed = tm.remove(AntiKey(2))
        @Expect(got, 4)
        @Expect(removed.isSome(), true)
    }
}
