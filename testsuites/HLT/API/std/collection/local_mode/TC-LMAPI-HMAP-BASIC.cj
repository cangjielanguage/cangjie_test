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
class Test_TC_LMAPI_HMAP_BASIC {
    // add returns None for a fresh key and the old value on overwrite
    @TestCase
    func addOverwriteReturnsOld(): Unit {
        let map: HashMap<Int64, Int64> @local! = HashMap<Int64, Int64>() @local!
        let first = map.add(1, 10)
        @Expect(first.isNone(), true)
        let second = map.add(1, 20)
        let old = match (second) { case Some(x) => x; case None => -1 }
        @Expect(old, 10)
        @Expect(map.size, 1)
    }

    // subscript read and write hit the mapped slots
    @TestCase
    func subscriptAndGet(): Unit {
        let map: HashMap<Int64, Int64> @local! = HashMap<Int64, Int64>() @local!
        map.add(1, 10)
        map.add(1, 20)
        map.add(2, 30)
        @Expect(map[2], 30)
        map[2] = 99
        @Expect(map[2], 99)
        let g = map.get(1)
        let got = match (g) { case Some(x) => x; case None => -1 }
        @Expect(got, 20)
        @Expect(map.get(9).isNone(), true)
    }

    // the shared view answers containment for keys and key sets
    @TestCase
    func sharedContains(): Unit {
        let map: HashMap<Int64, Int64> @local! = HashMap<Int64, Int64>() @local!
        map.add(1, 20)
        map.add(2, 99)
        let sh: HashMap<Int64, Int64> @local? = map
        @Expect(sh.contains(1), true)
        @Expect(sh.contains(9), false)
        let probe: ArrayList<Int64> @local! = ArrayList<Int64>() @local!
        probe.add(1)
        probe.add(2)
        @Expect(sh.contains(all: probe), true)
        probe.add(5)
        @Expect(sh.contains(all: probe), false)
    }

    // pair-array init, capacity init, key/value walks and text form
    @TestCase
    func initAndWalks(): Unit {
        let pairs: Array<(Int64, Int64)> @local! = [(3, 30), (4, 40)]
        let m2: HashMap<Int64, Int64> @local! = HashMap<Int64, Int64>(pairs) @local!
        @Expect(m2.size == 2 && m2[3] == 30)
        let m3: HashMap<Int64, Int64> @local! = HashMap<Int64, Int64>(8) @local!
        @Expect(m3.isEmpty(), true)
        let map: HashMap<Int64, Int64> @local! = HashMap<Int64, Int64>() @local!
        map.add(1, 20)
        map.add(2, 99)
        var ksum = 0
        for (k in map.keys()) { ksum += k }
        var vsum = 0
        for (v in map.values()) { vsum += v }
        @Expect(ksum == 3 && vsum == 119)
        @Expect(String(map.toString()).contains("99"), true)
    }
}
