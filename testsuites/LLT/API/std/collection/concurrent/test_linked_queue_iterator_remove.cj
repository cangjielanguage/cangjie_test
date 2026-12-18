/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// EXEC: %compiler %cmp_opt -o %n.%suffix %f %cmp_utest_opt
// EXEC: %run %run_opt %n.%suffix %run_utest_opt %run_args

import std.collection.concurrent.*
import std.sync.*
import std.time.*

class QueueTag {
    QueueTag(let id: Int64) {}
}

struct QueueEntry {
    QueueEntry(let id: Int64, let tag: QueueTag) {}
}

class PeekBox {
    public var x: Int64 = 42
}

struct PeekPair {
    public var a: Int64 = 111
    public var b: PeekBox

    public init(b: PeekBox) {
        this.b = b
    }
}

@Test
class LinkedQueueIteratorRemoveTest {
    @TestCase
    func testIteratorObservesSameBlockAddAfterCreation(): Unit {
        let queue = ConcurrentLinkedQueue<QueueEntry>()
        @Assert(queue.add(QueueEntry(1, QueueTag(1))))
        let iter = queue.iterator()
        let first = iter.next().getOrThrow()
        @Expect(first.id, 1)
        @Expect(first.tag.id, 1)

        // Add to the same 128-slot block after the iterator took its snapshot.
        @Assert(queue.add(QueueEntry(2, QueueTag(2))))
        let reader = spawn {
            let second = iter.next()
            let third = iter.next()
            (second, third)
        }
        var results: Option<(Option<QueueEntry>, Option<QueueEntry>)> = None
        try {
            results = Some(reader.get(Duration.second * 5))
        } catch (e: TimeoutException) {
            reader.cancel()
            @Fail("iterator failed to observe same-block append")
        }
        let (secondOpt, thirdOpt) = results.getOrThrow()
        let second = secondOpt.getOrThrow()
        @Expect(second.id, 2)
        @Expect(second.tag.id, 2)
        @Assert(thirdOpt.isNone())
    }

    @TestCase
    func testLinkedBlockingQueuePeekConcurrentUpdates(): Unit {
        let queue = LinkedBlockingQueue<PeekPair>(4)
        let box = PeekBox()
        let barrier = Barrier(5)
        let stop = AtomicBool(false)
        let workers = [
            spawn {
                barrier.wait(timeout: Duration.second * 10)
                while (!stop.load()) {
                    queue.tryAdd(PeekPair(box))
                }
            },
            spawn {
                barrier.wait(timeout: Duration.second * 10)
                while (!stop.load()) {
                    queue.tryAdd(PeekPair(box))
                }
            },
            spawn {
                barrier.wait(timeout: Duration.second * 10)
                while (!stop.load()) {
                    queue.tryRemove()
                }
            },
            spawn {
                barrier.wait(timeout: Duration.second * 10)
                while (!stop.load()) {
                    queue.tryRemove()
                }
            }
        ]
        barrier.wait(timeout: Duration.second * 10)
        var observed = 0
        let deadline = MonoTime.now() + Duration.second * 2
        while (MonoTime.now() < deadline) {
            if (let Some(v) <- queue.peek()) {
                @Expect(v.b.x, 42)
                observed++
                if (observed >= 10000) {
                    break
                }
            }
        }
        stop.store(true)
        @Assert(observed > 0)
        for (worker in workers) {
            try {
                worker.get(Duration.second * 10)
            } catch (e: TimeoutException) {
                worker.cancel()
                @Fail("queue worker failed to stop")
            }
        }
    }

    @TestCase
    func testIteratorPreservesUnconsumedSuffix(): Unit {
        let prefix = 257
        let total = 387
        for (_ in 0..32) {
            let queue = ConcurrentLinkedQueue<QueueEntry>()
            for (id in 1..=total) {
                queue.add(QueueEntry(id, QueueTag(id)))
            }
            let iter = queue.iterator()
            @Assert(iter.next().getOrThrow().id, 1)
            let iterating = AtomicBool(false)
            let remover = spawn {
                var valid = true
                let waitStart = MonoTime.now()
                while (!iterating.load() && (MonoTime.now() - waitStart).toMilliseconds() < 5000) {
                    sleep(Duration.millisecond)
                }
                for (id in 1..=prefix) {
                    let removed = queue.remove().getOrThrow()
                    valid = valid && removed.id == id && removed.tag.id == id
                }
                valid
            }
            try {
                iterating.store(true)
                var previous = 1
                var expected = prefix + 1
                while (let Some(entry) <- iter.next()) {
                    @Assert(entry.id > previous)
                    @Assert(entry.tag.id, entry.id)
                    // Only the removed prefix may have gaps, even across block boundaries.
                    if (entry.id > prefix) {
                        @Assert(entry.id, expected)
                        expected++
                    }
                    previous = entry.id
                }
                @Expect(expected, total + 1)
            } finally {
                @Assert(remover.get(Duration.second * 10))
            }
        }
    }
}
