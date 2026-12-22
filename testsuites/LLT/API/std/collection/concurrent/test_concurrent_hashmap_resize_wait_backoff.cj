/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */
// LEVEL: 0
// EXEC: %compiler %cmp_opt %f -o %output %cmp_utest_opt
// EXEC: %run %run_opt %output %run_utest_opt

/* Issue #1359: an inserter that finishes claiming stripes must not wait for
 * another claimant blocked on a stripe mutex. Both the original busy-spin
 * and the timer-based wait would prevent either insert from returning until
 * the blocker releases, irrespective of which claimant gets that stripe. */

import std.collection.concurrent.*
import std.sync.*
import std.time.*

func waitUntil(ready: () -> Bool, timeout: Duration): Bool {
    let deadline = MonoTime.now() + timeout
    while (MonoTime.now() < deadline) {
        if (ready()) {
            return true
        }
        sleep(Duration.millisecond * 10)
    }
    return ready()
}

/* White-box check through the iterator's bucket order, not an API guarantee.
 * Both inserted keys (8192 and 8208) sort before key 8176 at capacity 8192,
 * and after it at capacity 16384. Iteration does not trigger resize. */
func hasPublishedSuccessor(map: ConcurrentHashMap<Int64, Int64>, insertedKey: Int64): Bool {
    var sawLowerBucket = false
    for ((key, _) in map) {
        if (key == insertedKey) {
            return sawLowerBucket
        }
        if (key == 8176) {
            sawLowerBucket = true
        }
    }
    return false
}

@Test
class ConcurrentHashMapResizeWaitBackoffTest {
    @TestCase
    func earlyClaimantCanInsertBeforeLastStripeReports(): Unit {
        let setupKeys: Int64 = 512
        let map = ConcurrentHashMap<Int64, Int64>(4096, concurrencyLevel: 16)
        // Identity hashes divisible by 16 fill one count stripe. The 257th
        // insert grows 4096 to 8192; a count of 512 triggers the next resize.
        for (i in 0..setupKeys) {
            map.addIfAbsent(i * 16, i % 256)
        }
        @Assert(map.size, setupKeys)

        let blockerIn = AtomicBool(false)
        let releaseBlocker = AtomicBool(false)
        let blocker = spawn {
            map.entryView(7, {_ =>
                blockerIn.store(true)
                if (!waitUntil({ => releaseBlocker.load() }, Duration.second * 30)) {
                    throw Exception("Timed out waiting to release stripe 7")
                }
            })
        }
        let firstDone = AtomicBool(false)
        let secondDone = AtomicBool(false)
        try {
            @Assert(waitUntil({ => blockerIn.load() }, Duration.second * 5))
            // Either inserter can claim stripe 7. The other must return
            // while that stripe is held, regardless of their start order.
            let first = spawn {
                map.addIfAbsent(8192, 0)
                firstDone.store(true)
            }
            let second = spawn {
                map.addIfAbsent(8208, 1)
                secondDone.store(true)
            }
            try {
                @Assert(waitUntil({ => firstDone.load() || secondDone.load() }, Duration.second * 10))
                @Assert(firstDone.load() != secondDone.load())
                @Expect(map.get(16), Some(1))
                @Expect(map.get(8176), Some(255))
                @Expect(map.size, setupKeys + 1)
                let ((insertedKey, insertedValue), pendingKey) = if (firstDone.load()) {
                    ((8192, 0), 8208)
                } else {
                    ((8208, 1), 8192)
                }
                @Expect(map.get(insertedKey), Some(insertedValue))
                @Expect(map.get(pendingKey), None)
                @Expect(!hasPublishedSuccessor(map, insertedKey))
            } finally {
                releaseBlocker.store(true)
            }
            @Assert(waitUntil({ => firstDone.load() && secondDone.load() }, Duration.second * 10))
            first.get()
            second.get()
        } finally {
            releaseBlocker.store(true)
            blocker.get()
        }

        // Check publication before another write can trigger the resize.
        @Expect(hasPublishedSuccessor(map, 8192))
        @Expect(map.size, setupKeys + 2)
        @Expect(map.get(8192), Some(0))
        @Expect(map.get(8208), Some(1))
        @Expect(map.get(0), Some(0))
        @Expect(map.get(8176), Some(255))
        @Expect(map.get(7), None)
        let _ = map.addIfAbsent(12304, 7) // a new stripe-0 key still lands
        @Expect(map.get(12304), Some(7))
        @Expect(map.size, setupKeys + 3)
    }
}
