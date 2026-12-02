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
class TestArrayDequeReserveWrap {
    @TestCase
    func reserveWhileWrappedPreservesOrder(): Unit {
        let dq = ArrayDeque<Int64>()
        for (i in 1..9) { dq.addFirst(i) }
        let before = dq.toArray()
        dq.reserve(dq.capacity * 2 + 8)
        @Expect(dq.toArray(), before)
    }

    @TestCase
    func reserveThenAddHeadTail(): Unit {
        let dq = ArrayDeque<Int64>()
        for (i in 1..9) { dq.addFirst(i) }
        dq.reserve(dq.capacity * 2 + 8)
        dq.addFirst(100)
        dq.addLast(200)
        let arr = dq.toArray()
        @Expect(arr[0], 100)
        @Expect(arr[arr.size - 1], 200)
    }

    @TestCase
    func growWhileWrappedSeam(): Unit {
        let dq = ArrayDeque<Int64>()
        for (i in 1..9) { dq.addFirst(i) }
        for (i in 10..21) { dq.addFirst(i) }
        let a = dq.toArray()
        @Expect(a[0], 20)
        @Expect(a[1], 19)
        @Expect(a[10], 10)
        @Expect(a[11], 8)
        @Expect(a[a.size - 1], 1)
    }

    @TestCase
    func reserveEdgesSilentNoOp(): Unit {
        let dq = ArrayDeque<Int64>()
        for (i in 1..6) { dq.addLast(i) }
        let cap = dq.capacity
        let before = dq.toArray()
        dq.reserve(0)
        dq.reserve(2)
        dq.reserve(-1)
        @Expect(dq.capacity, cap)
        @Expect(dq.size, 5)
        @Expect(dq.toArray(), before)
    }

    @TestCase
    func emptyDequeFirstLastNone(): Unit {
        let empty = ArrayDeque<Int64>()
        @Expect(empty.first.isNone(), true)
        @Expect(empty.last.isNone(), true)
        @Expect(empty.removeFirst().isNone(), true)
        @Expect(empty.removeLast().isNone(), true)
    }

    @TestCase
    func interleaveAcrossSeam(): Unit {
        let dq = ArrayDeque<Int64>()
        for (i in 1..51) { dq.addLast(i) }
        for (i in 1..26) { let _ = dq.removeFirst() }
        for (i in 100..127) { dq.addFirst(i) }
        let a = dq.toArray()
        @Expect(a[0], 126)
        @Expect(a[1], 125)
        @Expect(a[a.size - 1], 50)
    }
}
