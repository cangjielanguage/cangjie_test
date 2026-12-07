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
class TestHashMapFloatKeys {
    @TestCase
    func nanKeyInsertedOnceNotFindable(): Unit {
        let nan = 0.0 / 0.0
        let hm = HashMap<Float64, Int64>()
        hm.add(nan, 1)
        @Expect(hm.size, 1)
        @Expect(hm.contains(nan), false)
        @Expect(hm.get(nan).isNone(), true)
    }

    @TestCase
    func nanKeyTwiceTwoEntries(): Unit {
        let nan = 0.0 / 0.0
        let hm = HashMap<Float64, Int64>()
        hm.add(nan, 1)
        hm.add(nan, 2)
        @Expect(hm.size, 2)
    }

    @TestCase
    func negZeroAndZeroSameKey(): Unit {
        let negZero = -1.0 * 0.0
        let hm = HashMap<Float64, Int64>()
        hm.add(negZero, 1)
        hm.add(0.0, 2)
        @Expect(hm.size, 1)
        @Expect(hm.get(0.0).isSome(), true)
    }

    @TestCase
    func nanHashSetSameBehavior(): Unit {
        let nan = 0.0 / 0.0
        let hs = HashSet<Float64>()
        hs.add(nan)
        @Expect(hs.size, 1)
        @Expect(hs.contains(nan), false)
    }

    @TestCase
    func arrayListContainsNanFalse(): Unit {
        let nan = 0.0 / 0.0
        let al = ArrayList<Float64>([1.0, nan, 2.0])
        @Expect(al.contains(nan), false)
    }

    @TestCase
    func normalFloatKeyWorks(): Unit {
        let hm = HashMap<Float64, Int64>()
        hm.add(1.5, 1)
        @Expect(hm.get(1.5).isSome(), true)
    }

    @TestCase
    func treeSetNanMixedNoCrash(): Unit {
        let nan = 0.0 / 0.0
        let ts = TreeSet<Float64>()
        ts.add(2.0)
        ts.add(nan)
        ts.add(1.0)
        @Expect(ts.size, 3)
        @Expect(ts.first.isSome(), true)
        var cnt = 0
        for (x in ts) { cnt += 1 }
        @Expect(cnt, 3)
    }
}
