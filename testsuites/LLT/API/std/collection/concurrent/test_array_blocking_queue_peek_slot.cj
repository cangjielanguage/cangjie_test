/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// AUDIT-602: peek preserves FIFO identity across slot reuse and worker handoff.
// EXEC: %compiler %cmp_opt -o %n.%suffix %f %cmp_utest_opt
// EXEC: %run %run_opt %n.%suffix %run_utest_opt %run_args

import std.collection.concurrent.*

class QueuePayload {
    public var id: Int64

    init(id: Int64) {
        this.id = id
    }
}

@Test
class ArrayBlockingQueuePeekTest {
    @TestCase
    func testPeekNeverReturnsZeroAcrossWrap(): Unit {
        let queue = ArrayBlockingQueue<QueuePayload>(2)
        for (round in 1..=8) {
            @Assert(queue.peek().isNone())

            let first = QueuePayload(round)
            let second = QueuePayload(-round)
            @Assert(queue.tryAdd(first))
            @Assert(queue.tryAdd(second))
            @Assert(!queue.tryAdd(QueuePayload(0)))

            let observedFirst = queue.peek().getOrThrow()
            @Expect(observedFirst.id, round)
            @Expect(queue.tryRemove().getOrThrow().id, round)

            let observedSecond = queue.peek().getOrThrow()
            @Expect(observedSecond.id, -round)
            @Expect(queue.tryRemove().getOrThrow().id, -round)
        }
        @Assert(queue.peek().isNone())
    }

    @TestCase
    func testPeekIsNonDestructiveForReferencePayloads(): Unit {
        let queue = ArrayBlockingQueue<QueuePayload>(2)
        let payload = QueuePayload(42)
        @Assert(queue.tryAdd(payload))

        for (_ in 0..3) {
            @Expect(queue.peek().getOrThrow().id, 42)
        }
        @Expect(queue.size, 1)
        @Expect(queue.tryRemove().getOrThrow().id, 42)
        @Assert(queue.peek().isNone())
    }

    @TestCase
    func testPeekPreservesPayloadDuringQueueUpdates(): Unit {
        let queue = ArrayBlockingQueue<Int64>(2)
        @Assert(queue.tryAdd(1))
        let observer = spawn {
            var valid = true
            for (_ in 0..64) {
                if (queue.peek() != Some(1)) {
                    valid = false
                }
            }
            valid
        }
        for (_ in 0..64) {
            @Assert(queue.tryAdd(1))
            @Expect(queue.tryRemove(), Some(1))
        }
        @Assert(observer.get())
        @Expect(queue.tryRemove(), Some(1))
        @Expect(queue.peek(), None)
    }
}
