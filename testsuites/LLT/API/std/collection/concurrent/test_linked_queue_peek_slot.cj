/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// AUDIT-976: peek and iteration preserve payload identity across block changes.
// EXEC: %compiler %cmp_opt -o %n.%suffix %f %cmp_utest_opt
// EXEC: %run %run_opt %n.%suffix %run_utest_opt %run_args

import std.collection.concurrent.*

class LinkPayload {
    public var id: Int64

    init(id: Int64) {
        this.id = id
    }
}

@Test
class LinkedQueuePeekSlotTest {
    @TestCase
    func testPeekAcrossBlockBoundaryKeepsPayload(): Unit {
        let linked = LinkedBlockingQueue<LinkPayload>()
        let concurrent = ConcurrentLinkedQueue<LinkPayload>()
        // BUF_SIZE is 128 per block; crossing it exercises the populated-then-
        // cleared slots of an earlier block while peeking the next one.
        for (value in 1..=132) {
            @Assert(linked.tryAdd(LinkPayload(value)))
            @Assert(concurrent.add(LinkPayload(value)))
        }
        for (value in 1..=132) {
            @Expect(linked.peek().getOrThrow().id, value)
            @Expect(linked.tryRemove().getOrThrow().id, value)
            @Expect(concurrent.peek().getOrThrow().id, value)
            @Expect(concurrent.remove().getOrThrow().id, value)
        }
        @Assert(linked.peek().isNone())
        @Assert(concurrent.peek().isNone())
    }

    @TestCase
    func testPeekIsNonDestructive(): Unit {
        let linked = LinkedBlockingQueue<LinkPayload>()
        let concurrent = ConcurrentLinkedQueue<LinkPayload>()
        @Assert(linked.tryAdd(LinkPayload(7)))
        @Assert(concurrent.add(LinkPayload(7)))

        for (_ in 0..3) {
            @Expect(linked.peek().getOrThrow().id, 7)
            @Expect(concurrent.peek().getOrThrow().id, 7)
        }
        @Expect(linked.size, 1)
        @Expect(concurrent.size, 1)
    }

    @TestCase
    func testIteratorNeverYieldsClearedSlot(): Unit {
        let concurrent = ConcurrentLinkedQueue<LinkPayload>()
        for (value in 1..=200) {
            @Assert(concurrent.add(LinkPayload(value)))
        }
        var count: Int64 = 0
        for (element in concurrent) {
            @Assert(element.id > 0)
            @Assert(element.id <= 200)
            count++
        }
        @Expect(count, 200)
    }

    @TestCase
    func testPeekPreservesPayloadDuringQueueUpdates(): Unit {
        let queue = ConcurrentLinkedQueue<Int64>()
        @Assert(queue.add(7))
        let observer = spawn {
            var valid = true
            for (_ in 0..132) {
                if (queue.peek() != Some(7)) {
                    valid = false
                }
            }
            valid
        }
        for (_ in 0..132) {
            @Assert(queue.add(7))
            @Expect(queue.remove(), Some(7))
        }
        @Assert(observer.get())
        @Expect(queue.remove(), Some(7))
        @Expect(queue.peek(), None)
    }
}
