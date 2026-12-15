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
class Test_TC_LMAPI_HMAP_MUTATE {
    // addIfAbsent keeps the present value and reports None for fresh keys
    @TestCase
    func addIfAbsentKeepsOld(): Unit {
        let map: HashMap<Int64, Int64> @local! = HashMap<Int64, Int64>() @local!
        map.add(1, 10)
        let exist = map.addIfAbsent(1, 99)
        let ex = match (exist) { case Some(x) => x; case None => -1 }
        @Expect(ex, 10)
        @Expect(map[1], 10)
        let ins = map.addIfAbsent(2, 20)
        @Expect(ins.isNone(), true)
        @Expect(map.size, 2)
    }

    // replace swaps the value in place and reports the old one
    @TestCase
    func replaceHitAndMiss(): Unit {
        let map: HashMap<Int64, Int64> @local! = HashMap<Int64, Int64>() @local!
        map.add(1, 10)
        map.addIfAbsent(2, 20)
        let hit = map.replace(1, 50)
        let hitOld = match (hit) { case Some(x) => x; case None => -1 }
        @Expect(hitOld, 10)
        @Expect(map[1], 50)
        let miss = map.replace(9, 90)
        @Expect(miss.isNone() && map.size == 2)
    }

    // remove reports the evicted value; missing keys leave the map intact
    @TestCase
    func removeReturnsOld(): Unit {
        let map: HashMap<Int64, Int64> @local! = HashMap<Int64, Int64>() @local!
        map.add(1, 10)
        map.addIfAbsent(2, 20)
        map.replace(1, 50)
        let rm = map.remove(1)
        let rmOld = match (rm) { case Some(x) => x; case None => -1 }
        @Expect(rmOld, 50)
        let rmMiss = map.remove(9)
        @Expect(rmMiss.isNone(), true)
        let removed = match (rm) { case Some(x) => x; case None => -1 }
        @Expect(removed, 50)
        @Expect(map.size, 1)
    }

    // mapValues, filter, clone and toArray project the surviving entries
    @TestCase
    func mapValuesFilterClone(): Unit {
        let map: HashMap<Int64, Int64> @local! = HashMap<Int64, Int64>() @local!
        map.add(1, 10)
        map.addIfAbsent(2, 20)
        map.remove(1)
        let mv = map.mapValues({_, v => v * 2})
        @Expect(mv[2], 40)
        let fl = map.filter({_, v => v > 25})
        @Expect(fl.size, 0)
        let cl = map.clone()
        cl[2] = 77
        @Expect(map[2] == 20 && cl[2] == 77)
        @Expect(cl.size == 1 && map.size == 1)
        let ta: Array<(Int64, Int64)> @local! = map.toArray()
        @Expect(ta.size == 1 && ta[0][1] == 20)
    }
}
