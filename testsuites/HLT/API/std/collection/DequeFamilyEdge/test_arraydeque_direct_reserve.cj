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
class TestArrayDequeDirectReserve {
    @TestCase
    func addFirstMirrorReserveKeepsContent(): Unit {
        let d = ArrayDeque<Int64>()
        for (i in 0..5) { d.addFirst(i) }
        let _ = d.removeLast()
        let _ = d.removeLast()
        d.addFirst(7)
        d.reserve(50)
        let got = d.toArray()
        var ok = got.size == 5
        if (ok) {
            let want = [7, 4, 3, 2, 1]
            for (i in 0..5) { if (got[i] != want[i]) { ok = false } }
        }
        @Expect(ok, true)
    }

    @TestCase
    func wrapHeavyReserveKeepsContent(): Unit {
        let d = ArrayDeque<Int64>()
        for (i in 0..8) { d.addLast(i) }
        for (_i in 0..3) { let _ = d.removeFirst() }
        d.addFirst(90)
        d.addFirst(91)
        d.reserve(50)
        let got = d.toArray()
        var ok = got.size == 7
        if (ok) {
            let want = [91, 90, 3, 4, 5, 6, 7]
            for (i in 0..7) { if (got[i] != want[i]) { ok = false } }
        }
        @Expect(ok, true)
    }

    @TestCase
    func bothEndsInterleaveReserveHealthy(): Unit {
        let d = ArrayDeque<Int64>()
        d.addLast(0)
        d.addLast(1)
        d.addLast(2)
        d.addFirst(90)
        d.addFirst(91)
        let _ = d.removeFirst()
        let _ = d.removeLast()
        d.addLast(3)
        d.reserve(50)
        let got = d.toArray()
        var ok = got.size == 4
        if (ok) {
            let want = [90, 0, 1, 3]
            for (i in 0..4) { if (got[i] != want[i]) { ok = false } }
        }
        @Expect(ok, true)
    }

    @TestCase
    func addFirstNaturalGrowthHealthy(): Unit {
        let d = ArrayDeque<Int64>()
        for (i in 0..16) { d.addFirst(i) }
        let got = d.toArray()
        var ok = got.size == 16
        if (ok) {
            for (i in 0..16) { if (got[i] != 15 - i) { ok = false } }
        }
        @Expect(ok, true)
        d.reserve(50)
        @Expect(d.toArray().size, 16)
    }

    @TestCase
    func iteratorConsistentWithToArray(): Unit {
        let d = ArrayDeque<Int64>()
        for (i in 1..5) { d.addLast(i) }
        let _ = d.removeFirst()
        let _ = d.removeFirst()
        d.addLast(5)
        d.reserve(50)
        let arr = d.toArray()
        var idx = 0
        var consistent = true
        for (x in d) {
            if (idx >= arr.size || arr[idx] != x) { consistent = false }
            idx += 1
        }
        if (idx != arr.size) { consistent = false }
        @Expect(consistent, true)
    }
}
