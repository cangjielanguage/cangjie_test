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
class TestArrayQueueReserveWrap {
    @TestCase
    func arrayQueueReserveAfterDrainKeepsContent(): Unit {
        let q = ArrayQueue<Int64>()
        for (i in 0..5) { q.add(i) }
        let _ = q.remove()
        q.reserve(50)
        let got = q.toArray()
        var ok = got.size == 4
        if (ok) {
            for (i in 0..4) {
                if (got[i] != i + 1) { ok = false }
            }
        }
        @Expect(ok, true)
        var drainOk = true
        for (i in 1..5) {
            if (q.remove() != Some(i)) { drainOk = false }
        }
        @Expect(drainOk, true)
    }

    @TestCase
    func arrayStackReserveAfterDrainKeepsContent(): Unit {
        let s = ArrayStack<Int64>()
        for (i in 0..5) { s.add(i) }
        let _ = s.remove()
        s.reserve(50)
        @Expect(s.remove(), Some(3))
        @Expect(s.remove(), Some(2))
        @Expect(s.remove(), Some(1))
        @Expect(s.remove(), Some(0))
        @Expect(s.size, 0)
    }

    @TestCase
    func arrayQueueNoDrainReserveKeepsContent(): Unit {
        let q = ArrayQueue<Int64>()
        for (i in 0..5) { q.add(i) }
        q.reserve(50)
        let got = q.toArray()
        var ok = got.size == 5
        if (ok) {
            for (i in 0..5) {
                if (got[i] != i) { ok = false }
            }
        }
        @Expect(ok, true)
    }

    @TestCase
    func arrayQueueFifoBaseline(): Unit {
        let q = ArrayQueue<Int64>()
        for (i in 0..8) { q.add(i) }
        for (_i in 0..3) { let _ = q.remove() }
        q.add(100)
        @Expect(q.remove(), Some(3))
        @Expect(q.remove(), Some(4))
        @Expect(q.remove(), Some(5))
        @Expect(q.remove(), Some(6))
        @Expect(q.remove(), Some(7))
        @Expect(q.remove(), Some(100))
        @Expect(q.size, 0)
    }
}
