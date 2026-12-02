/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 * 
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 2
// EXEC: %compiler %cmp_opt -o %output %f %cmp_utest_opt
// RUN-EXEC: %run %run_opt %output %run_utest_opt %run_args

import std.collection.*
import std.collection.concurrent.*
import std.sync.*
import std.time.*
import std.unittest.*
import std.unittest.testmacro.*

@Test
class TestQueueIntegrity {
    @TestCase
    func arrayBlockingQueueProducerConsumerNoLossNoDup(): Unit {
        let q = ArrayBlockingQueue<Int64>(8)
        let total = 1000
        let consumed = AtomicInt64(0)
        let counts = ConcurrentHashMap<Int64, Int64>()
        let addErrCount = AtomicInt64(0)
        let jobs = Array<Future<Unit>>(4, repeat: unsafe {
            zeroValue<Future<Unit>>()
        })
        for (p in 0..2) {
            jobs[p] = spawn {
                for (i in 0..500) {
                    try {
                        q.add(p * 500 + i)
                    } catch (e: Exception) {
                        let _ = addErrCount.fetchAdd(1)
                    }
                }
            }
        }
        for (c in 0..2) {
            jobs[2 + c] = spawn {
                var polls = 0
                while (consumed.load() < total && polls < 500) {
                    let got = q.remove(Duration.millisecond * 20)
                    if (let Some(v) <- got) {
                        let _ = consumed.fetchAdd(1)
                        let _ = counts.add(v, 1)
                    } else {
                        polls += 1
                    }
                }
            }
        }
        for (j in 2..4) {
            jobs[j].get()
        }
        while (q.tryRemove().isSome()) {
            let _ = consumed.fetchAdd(1)
        }
        for (j in 0..2) {
            jobs[j].get()
        }
        @Expect(consumed.load(), total)
        @Expect(counts.size, total)
        @Expect(addErrCount.load(), 0)
    }

    @TestCase
    func abqFullBoundarySemantics(): Unit {
        let q2 = ArrayBlockingQueue<Int64>(2)
        q2.add(1)
        q2.add(2)
        @Expect(q2.tryAdd(3), false)
        @Expect(q2.add(3, Duration.Zero), false)
        @Expect(q2.remove(Duration.Zero).getOrThrow(), 1)
        @Expect(q2.tryRemove().getOrThrow(), 2)
        @Expect(q2.remove(Duration.Zero).isNone(), true)
        @Expect(q2.tryRemove().isNone(), true)
        @Expect(q2.peek().isNone(), true)
    }

    @TestCase
    func abqAddOnFullBlocksUntilSpace(): Unit {
        let q4 = ArrayBlockingQueue<Int64>(1)
        q4.add(1)
        let fullRes = AtomicInt64(0)
        let fullAdd = spawn {
            try {
                q4.add(2)
                let _ = fullRes.store(1)
            } catch (e: Exception) {
                let _ = fullRes.store(-2)
            }
        }
        var blocked = false
        try {
            let _ = fullAdd.get(Duration.millisecond * 60)
        } catch (e: TimeoutException) {
            blocked = true
            let _ = q4.tryRemove()
            let _ = fullAdd.get()
        }
        @Expect(blocked, true)
        @Expect(fullRes.load(), 1)
    }

    @TestCase
    func abqRemoveOnEmptyBlocksUntilOffer(): Unit {
        let q5 = ArrayBlockingQueue<Int64>(2)
        let rmRes = AtomicInt64(-1)
        let rmF = spawn {
            try {
                let v = q5.remove()
                let _ = rmRes.store(v)
            } catch (e: Exception) {
                let _ = rmRes.store(-2)
            }
        }
        var blocked = false
        try {
            let _ = rmF.get(Duration.millisecond * 60)
        } catch (e: TimeoutException) {
            blocked = true
            let _ = q5.tryAdd(77)
            let _ = rmF.get()
        }
        @Expect(blocked, true)
        @Expect(rmRes.load(), 77)
    }

    @TestCase
    func linkedBlockingQueueBoundaryAndIntegrity(): Unit {
        let lq = LinkedBlockingQueue<Int64>(4)
        lq.add(1)
        lq.add(2)
        lq.add(3)
        lq.add(4)
        @Expect(lq.tryAdd(5), false)
        @Expect(lq.add(5, Duration.Zero), false)
        @Expect(lq.remove(Duration.Zero).getOrThrow(), 1)
        while (lq.tryRemove().isSome()) {
        }
        @Expect(lq.remove(Duration.Zero).isNone(), true)
        @Expect(lq.tryRemove().isNone(), true)

        let lq3 = LinkedBlockingQueue<Int64>(8)
        let consumed3 = AtomicInt64(0)
        let counts3 = ConcurrentHashMap<Int64, Int64>()
        let addErr3 = AtomicInt64(0)
        let jobs3 = Array<Future<Unit>>(4, repeat: unsafe {
            zeroValue<Future<Unit>>()
        })
        for (p in 0..2) {
            jobs3[p] = spawn {
                for (i in 0..500) {
                    try {
                        lq3.add(p * 500 + i)
                    } catch (e: Exception) {
                        let _ = addErr3.fetchAdd(1)
                    }
                }
            }
        }
        for (c in 0..2) {
            jobs3[2 + c] = spawn {
                var polls = 0
                while (consumed3.load() < 1000 && polls < 500) {
                    let got = lq3.remove(Duration.millisecond * 20)
                    if (let Some(v) <- got) {
                        let _ = consumed3.fetchAdd(1)
                        let _ = counts3.add(v, 1)
                    } else {
                        polls += 1
                    }
                }
            }
        }
        for (j in 2..4) {
            jobs3[j].get()
        }
        while (lq3.tryRemove().isSome()) {
            let _ = consumed3.fetchAdd(1)
        }
        for (j in 0..2) {
            jobs3[j].get()
        }
        @Expect(consumed3.load(), 1000)
        @Expect(counts3.size, 1000)
        @Expect(addErr3.load(), 0)
    }

    @TestCase
    func concurrentLinkedQueueAddRemoveIntegrity(): Unit {
        let cq = ConcurrentLinkedQueue<Int64>()
        let pushed = AtomicInt64(0)
        let addFalse = AtomicInt64(0)
        let jobsC = Array<Future<Unit>>(4, repeat: unsafe {
            zeroValue<Future<Unit>>()
        })
        for (p in 0..4) {
            jobsC[p] = spawn {
                for (i in 0..250) {
                    if (cq.add(p * 250 + i)) {
                        let _ = pushed.fetchAdd(1)
                    } else {
                        let _ = addFalse.fetchAdd(1)
                    }
                }
            }
        }
        for (j in 0..4) {
            jobsC[j].get()
        }
        @Expect(pushed.load() == 1000 && cq.size == 1000, true)
        @Expect(addFalse.load(), 0)

        let cq2 = ConcurrentLinkedQueue<Int64>()
        for (i in 0..1000) {
            cq2.add(i)
        }
        let popped = AtomicInt64(0)
        let cnt2 = ConcurrentHashMap<Int64, Int64>()
        let jobsR = Array<Future<Unit>>(4, repeat: unsafe {
            zeroValue<Future<Unit>>()
        })
        for (c in 0..4) {
            jobsR[c] = spawn {
                while (popped.load() < 1000) {
                    let got = cq2.remove()
                    if (let Some(v) <- got) {
                        let _ = popped.fetchAdd(1)
                        let _ = cnt2.add(v, 1)
                    } else {
                        ()
                    }
                }
            }
        }
        for (j in 0..4) {
            jobsR[j].get()
        }
        @Expect(popped.load(), 1000)
        @Expect(cnt2.size, 1000)
    }

    @TestCase
    func clqWeaklyConsistentIterationNoThrow(): Unit {
        let cq3 = ConcurrentLinkedQueue<Int64>()
        for (i in 0..2000) {
            cq3.add(i)
        }
        let reaper = spawn {
            var n = 0
            while (n < 1000) {
                if (cq3.remove().isSome()) {
                    n += 1
                }
            }
        }
        var observed = 0
        var threw = false
        try {
            for (v in cq3) {
                let _ = v
                observed += 1
            }
        } catch (e: Exception) {
            threw = true
        }
        reaper.get()
        @Expect(threw, false)
        @Expect(observed <= 2000, true)
        @Expect(cq3.size, 1000)
    }
}
