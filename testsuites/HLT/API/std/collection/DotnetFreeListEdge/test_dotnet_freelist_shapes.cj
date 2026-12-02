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
class TestDotnetFreeListShapes {
    @TestCase
    func hashMapFreeListReuse(): Unit {
        let hm = HashMap<Int64, Int64>()
        for (i in 0..1000) { hm.add(i, i * 10) }
        for (i in 0..1000) {
            if (i % 2 == 1) { let _ = hm.remove(i) }
        }
        for (i in 0..500) { hm.add(1000 + i, (1000 + i) * 10) }
        var cnt = 0
        var dup = false
        let seen = HashSet<Int64>()
        var valOk = true
        for (kv in hm) {
            if (!seen.add(kv[0])) { dup = true }
            if (kv[1] != kv[0] * 10) { valOk = false }
            cnt += 1
        }
        @Expect(hm.size, 1000)
        @Expect(cnt, 1000)
        @Expect(dup, false)
        @Expect(valOk, true)
    }

    @TestCase
    func hashMapFreeListChurn10Rounds(): Unit {
        let hm = HashMap<Int64, Int64>()
        for (round in 0..10) {
            let base = round * 500
            for (i in 0..500) { hm.add(base + i, i) }
            for (i in 0..499) { let _ = hm.remove(base + i) }
            @Expect(hm.size, round + 1)
        }
        var cnt = 0
        let seen = HashSet<Int64>()
        for (kv in hm) {
            if (!seen.add(kv[0])) { }
            cnt += 1
        }
        @Expect(hm.size, 10)
        @Expect(cnt, 10)
    }

    @TestCase
    func hashMapSameKeyReAddAfterRemoval(): Unit {
        let hm = HashMap<Int64, Int64>()
        for (i in 0..100) { hm.add(i, i) }
        for (i in 0..50) { let _ = hm.remove(i) }
        for (i in 0..50) {
            hm.add(i, i * 100)
            @Expect(hm.get(i).getOrThrow(), i * 100)
        }
        var cnt = 0
        for (_kv in hm) { cnt += 1 }
        @Expect(hm.size, 100)
        @Expect(cnt, 100)
    }

    @TestCase
    func hashSetFreeListReuse(): Unit {
        let hs = HashSet<Int64>()
        for (i in 0..1000) { hs.add(i) }
        for (i in 0..1000) {
            if (i % 3 == 0) { let _ = hs.remove(i) }
        }
        for (i in 0..400) { hs.add(1000 + i) }
        var cnt = 0
        var dup = false
        let seen = HashSet<Int64>()
        for (x in hs) {
            if (!seen.add(x)) { dup = true }
            cnt += 1
        }
        @Expect(hs.size, 1000 - 334 + 400)
        @Expect(cnt, hs.size)
        @Expect(dup, false)
    }

    @TestCase
    func heavyFreeListRepeatedFullIteration(): Unit {
        let hs = HashSet<Int64>()
        for (i in 0..1000) { hs.add(i) }
        for (i in 0..1000) {
            if (i % 3 == 0) { let _ = hs.remove(i) }
        }
        for (i in 0..400) { hs.add(1000 + i) }
        for (pass in 0..5) {
            var c = 0
            let s = HashSet<Int64>()
            for (x in hs) {
                if (!s.add(x)) { @Expect(true, false) }
                c += 1
            }
            @Expect(c, hs.size)
        }
    }

    @TestCase
    func treeMapControlAscending(): Unit {
        let tm = TreeMap<Int64, Int64>()
        for (i in 0..1000) { tm.add(i, i * 10) }
        for (i in 0..1000) {
            if (i % 2 == 1) { let _ = tm.remove(i) }
        }
        for (i in 0..500) { tm.add(1000 + i, (1000 + i) * 10) }
        var cnt = 0
        var ascOk = true
        var prev: Int64 = -1
        for (kv in tm) {
            if (kv[0] <= prev) { ascOk = false }
            prev = kv[0]
            cnt += 1
        }
        @Expect(tm.size, 1000)
        @Expect(cnt, 1000)
        @Expect(ascOk, true)
    }
}
