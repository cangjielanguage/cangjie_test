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
class TestRangeKeys {
    @TestCase
    func rangeInt64SatisfiesHashConstraints(): Unit {
        let hm = HashMap<Range<Int64>, Int64>()
        let k1: Range<Int64> = 0..10
        let k2: Range<Int64> = 0..10
        hm.add(k1, 1)
        @Expect(hm.size, 1)
        @Expect(hm.get(k2).getOrThrow(), 1)
    }

    @TestCase
    func stepParticipatesInEquality(): Unit {
        let hm = HashMap<Range<Int64>, Int64>()
        let k1: Range<Int64> = 0..10
        let kStep: Range<Int64> = Range<Int64>(0, 10, 2, true, true, false)
        hm.add(k1, 1)
        hm.add(kStep, 2)
        @Expect(hm.size, 2)
        @Expect(hm.get(kStep).getOrThrow(), 2)
        @Expect(hm.get(k1).getOrThrow(), 1)
    }

    @TestCase
    func openEndedRangeEquality(): Unit {
        let hm = HashMap<Range<Int64>, Int64>()
        let open1: Range<Int64> = Range<Int64>(0, 0, 1, true, false, false)
        let open2: Range<Int64> = Range<Int64>(0, 0, 1, true, false, false)
        hm.add(open1, 1)
        @Expect(hm.size, 1)
        @Expect(hm.get(open2).getOrThrow(), 1)
    }

    @TestCase
    func negativeBoundsRangeKey(): Unit {
        let hm = HashMap<Range<Int64>, Int64>()
        let neg: Range<Int64> = -5..5
        hm.add(neg, 1)
        @Expect(hm.size, 1)
        @Expect(hm.get(neg).getOrThrow(), 1)
    }
}
