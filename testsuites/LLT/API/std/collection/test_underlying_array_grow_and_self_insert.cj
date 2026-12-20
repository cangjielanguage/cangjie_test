/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// EXEC: %compiler %cmp_opt %f -o %output %cmp_utest_opt
// EXEC: %run %run_opt %output %run_utest_opt

import std.unittest.*
import std.unittest.testmacro.*
import std.collection.*

/*
 * Regression tests for ArrayDeque.grow() and ArrayList underlying-array bugs
 * (issue 1495, AUDIT Case 08 findings 3 and 4).
 *
 * 1) ArrayDeque.grow() swapped the `srcStart`/`dstStart` arguments of
 *    Array.copyTo in the `_head < _tail` branch: the live elements were read
 *    from index 0 (instead of `_head`) and written at `_head` (instead of 0),
 *    so a reserve() after removeFirst() dropped live elements and yielded
 *    zeroValue ones.
 *
 * 2) ArrayList add(all: self, at:) read the source storage after grow() had
 *    replaced `myData`, copying the zeroed new buffer instead of the old one.
 *
 * Note: the ArrayList skip(0) capacity-as-size finding is tracked and fixed
 * by a separate PR (issue 1191 family) and is deliberately not covered here
 * to avoid overlapping changes; the ArrayList closed-range slice bound check
 * is likewise a separate issue (1423) with its own fix and regression tests.
 */

@Test
class ArrayDequeGrowTest {
    @TestCase
    func testReserveAfterRemoveFirstKeepsElements(): Unit {
        let dq = ArrayDeque<Int64>()
        dq.addLast(111)
        dq.addLast(222)
        @Expect(dq.removeFirst().getOrThrow(), 111)
        dq.reserve(16)
        // The remaining element (head = 1, tail = 2 in the old buffer) must
        // survive the grow and land at index 0 of the new buffer.
        @Expect(dq.removeFirst().getOrThrow(), 222)
        @Expect(dq.removeFirst().isNone(), true)
    }

    @TestCase
    func testReserveKeepsFullQueue(): Unit {
        let dq = ArrayDeque<Int64>()
        for (i in 0..40) {
            dq.addLast(i)
        }
        // Consume some from the front so _head > 0, then grow.
        for (_ in 0..10) {
            dq.removeFirst()
        }
        dq.reserve(64)
        @Expect(dq.size, 30)
        @Expect(dq.removeFirst().getOrThrow(), 10)
        @Expect(dq.removeLast().getOrThrow(), 39)
    }

    @TestCase
    func testReserveOnWrappedQueueKeepsElements(): Unit {
        let dq = ArrayDeque<Int64>(8)
        for (i in 0..8) {
            dq.addLast(i)
        }
        // Wrap the ring: remove from front, add to back.
        for (_ in 0..5) {
            dq.removeFirst()
        }
        for (i in 10..14) {
            dq.addLast(i)
        }
        dq.reserve(16)
        @Expect(dq.size, 7)
        @Expect(dq.removeFirst().getOrThrow(), 5)
        @Expect(dq.removeLast().getOrThrow(), 13)
    }
}

@Test
class ArrayListUnderlyingArrayTest {
    @TestCase
    func testSelfInsertAtKeepsElements(): Unit {
        let selfList = ArrayList<Int64>([10, 20, 30])
        selfList.add(all: selfList, at: 1)
        @Expect(selfList.size, 6)
        @Expect(selfList[0], 10)
        @Expect(selfList[1], 10)
        @Expect(selfList[2], 20)
        @Expect(selfList[3], 30)
        @Expect(selfList[4], 20)
        @Expect(selfList[5], 30)
    }

    @TestCase
    func testSelfInsertAppendKeepsElements(): Unit {
        let selfList = ArrayList<Int64>([10, 20, 30])
        selfList.add(all: selfList)
        @Expect(selfList.size, 6)
        @Expect(selfList[3], 10)
        @Expect(selfList[5], 30)
    }

    @TestCase
    func testInsertOtherListAtKeepsElements(): Unit {
        let target = ArrayList<Int64>([10, 20, 30])
        let other = ArrayList<Int64>([100, 200])
        target.add(all: other, at: 1)
        @Expect(target.size, 5)
        @Expect(target[0], 10)
        @Expect(target[1], 100)
        @Expect(target[2], 200)
        @Expect(target[3], 20)
        @Expect(target[4], 30)
        // The source list is untouched.
        @Expect(other.size, 2)
        @Expect(other[0], 100)
    }
}
