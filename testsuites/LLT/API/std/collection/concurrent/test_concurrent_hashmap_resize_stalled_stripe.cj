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

const INITIAL_CAPACITY: Int64 = 4096
const CONCURRENCY_LEVEL: Int64 = 16
const KEY_STRIDE: Int64 = 16
const VALUE_CYCLE: Int64 = 256
const SETUP_KEYS: Int64 = 512
const HELD_STRIPE_KEY: Int64 = 7
const FIRST_KEY: Int64 = 8192
const SECOND_KEY: Int64 = 8208
const ANCHOR_KEY: Int64 = 8176
const EXTRA_KEY: Int64 = 12304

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
 * FIRST_KEY and SECOND_KEY sort before ANCHOR_KEY at capacity 8192, and after
 * it at capacity 16384. Iteration does not trigger resize. */
func hasPublishedSuccessor(map: ConcurrentHashMap<Int64, Int64>, insertedKey: Int64): Bool {
    var sawLowerBucket = false
    for ((key, _) in map) {
        if (key == insertedKey) {
            return sawLowerBucket
        }
        if (key == ANCHOR_KEY) {
            sawLowerBucket = true
        }
    }
    return false
}

@Test
class ConcurrentHashMapResizeStalledStripeTest {
    @TestCase
    func earlyClaimantCanInsertBeforeLastStripeReports(): Unit {
        let map = ConcurrentHashMap<Int64, Int64>(INITIAL_CAPACITY, concurrencyLevel: CONCURRENCY_LEVEL)
        // Identity hashes divisible by CONCURRENCY_LEVEL fill one count stripe.
        // The 257th insert doubles INITIAL_CAPACITY; SETUP_KEYS triggers the
        // next resize.
        for (i in 0..SETUP_KEYS) {
            map.addIfAbsent(i * KEY_STRIDE, i % VALUE_CYCLE)
        }
        @Assert(map.size, SETUP_KEYS)

        let blockerIn = AtomicBool(false)
        let releaseBlocker = AtomicBool(false)
        let blocker = spawn {
            map.entryView(HELD_STRIPE_KEY, {_ =>
                blockerIn.store(true)
                if (!waitUntil({ => releaseBlocker.load() }, Duration.second * 30)) {
                    throw Exception("Timed out waiting to release the held stripe")
                }
            })
        }
        let firstDone = AtomicBool(false)
        let secondDone = AtomicBool(false)
        try {
            @Assert(waitUntil({ => blockerIn.load() }, Duration.second * 5))
            // Either inserter can claim the held stripe. The other must return
            // while it is held, regardless of their start order.
            let first = spawn {
                map.addIfAbsent(FIRST_KEY, 0)
                firstDone.store(true)
            }
            let second = spawn {
                map.addIfAbsent(SECOND_KEY, 1)
                secondDone.store(true)
            }
            try {
                @Assert(waitUntil({ => firstDone.load() || secondDone.load() }, Duration.second * 10))
                @Assert(firstDone.load() != secondDone.load())
                @Expect(map.get(KEY_STRIDE), Some(1))
                @Expect(map.get(ANCHOR_KEY), Some(VALUE_CYCLE - 1))
                @Expect(map.size, SETUP_KEYS + 1)
                let ((insertedKey, insertedValue), pendingKey) = if (firstDone.load()) {
                    ((FIRST_KEY, 0), SECOND_KEY)
                } else {
                    ((SECOND_KEY, 1), FIRST_KEY)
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
        @Expect(hasPublishedSuccessor(map, FIRST_KEY))
        @Expect(map.size, SETUP_KEYS + 2)
        @Expect(map.get(FIRST_KEY), Some(0))
        @Expect(map.get(SECOND_KEY), Some(1))
        @Expect(map.get(0), Some(0))
        @Expect(map.get(ANCHOR_KEY), Some(VALUE_CYCLE - 1))
        @Expect(map.get(HELD_STRIPE_KEY), None)
        let _ = map.addIfAbsent(EXTRA_KEY, 7) // a new stripe-0 key still lands
        @Expect(map.get(EXTRA_KEY), Some(7))
        @Expect(map.size, SETUP_KEYS + 3)
    }
}
