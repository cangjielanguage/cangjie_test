/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */
// EXEC: %compiler %cmp_opt %f -o %output %cmp_utest_opt
// EXEC: %run %run_opt %output %run_utest_opt

/*
 * LLT regression test: ConcurrentHashMap resize publish wait (issue #1359).
 *
 * In stdlib/libs/std/collection/concurrent/concurrent_hash_map.cj,
 * tryResizeWithTable() hands stripe claims out in advance
 * (migratingIndex.fetchAdd), but a claimant only reports its completed
 * stripes when its whole claim loop exits (migratedIndex.fetchAdd). A
 * claimant stalled inside migrate() is therefore invisible to the thread
 * that wins the table-version CAS, and that elected publisher waits until
 * the last stripe is reported. The wait itself must end on time; how it
 * spends the time (bare spin vs bounded spin plus a timer sleep) is what
 * this case exercises.
 *
 * Test strategy: stall a claimant on a stripe mutex held by a slow
 * entryView callback, then let a second inserter cross the same resize
 * threshold so that it elects itself publisher and enters the publish wait.
 * Correctness only (no CPU assertion: /proc-based bounds are flaky on
 * shared CI):
 *   - while the blocker holds the stripe, the publisher's addIfAbsent must
 *     NOT return (publication is still gated on full migration) and reads
 *     must keep working;
 *   - after the blocker releases, both addIfAbsent calls must return and
 *     the map must be consistent (exact size, values readable) and still
 *     usable for new writes.
 *
 * Determinism of the public-API call sequence (Int64.hashCode is identity,
 * concurrencyLevel is 16, COUNT_SIZE is 4, so a size-s table resizes once a
 * counts stripe holds s / 16 keys):
 *   - a capacity-4096 (2^12) table takes 256 stripe-0 keys; one more add
 *     fires the warm-up resize to 8192 (2^13) buckets;
 *   - 255 more stripe-0 keys bring counts[0] to 512 = 8192 / 16, so the
 *     next stripe-0 add crosses the resize threshold;
 *   - the blocker holds stripe 7 for a few seconds inside an entryView
 *     callback (its key 7 hashes to counts[7], so that call does not
 *     resize), the first inserter claims stripes 0..7 and blocks at 7, and
 *     the second claims 8..15, reports its 8 stripes, wins the version CAS
 *     and waits for the missing 8.
 */

import std.collection.concurrent.*
import std.sync.*
import std.time.*

/* Wait up to ms for f to become true. */
func waitFlag(f: AtomicBool, ms: Int64): Bool {
    let deadline = MonoTime.now() + Duration.millisecond * ms
    while (MonoTime.now() < deadline) {
        if (f.load()) {
            return true
        }
        sleep(Duration.millisecond * 10)
    }
    return f.load()
}

@Test
class ConcurrentHashMapResizeWaitBackoffTest {
    @TestCase
    func publisherWaitsForStalledStripeClaimant(): Unit {
        let setupKeys: Int64 = 512
        let holdMs: Int64 = 3000
        let map = ConcurrentHashMap<Int64, Int64>(4096)
        for (i in 0..256) {
            map.addIfAbsent(i * 16, i) // counts[0]: 255 -> 256
        }
        map.addIfAbsent(4096, 0) // counts[0] = 256: warm-up resize to 8192 buckets
        for (i in 1..=255) {
            map.addIfAbsent((256 + i) * 16, i) // counts[0] = 512 = 8192 / 16
        }
        @Expect(map.size, setupKeys)

        let blockerIn = AtomicBool(false)
        let blocker = spawn {
            map.entryView(7, {_ =>
                blockerIn.store(true)
                sleep(Duration.millisecond * holdMs)
            })
        }
        @Assert(waitFlag(blockerIn, 5000))

        // Claimant: claims stripes 0.. and blocks at stripe 7.
        let firstDone = AtomicBool(false)
        let first = spawn {
            map.addIfAbsent(8192, 0)
            firstDone.store(true)
        }
        sleep(Duration.millisecond * 500)
        @Assert(!firstDone.load())

        // Publisher: claims the remaining stripes, wins the version CAS and
        // enters the publish wait for the stalled claimant.
        let secondDone = AtomicBool(false)
        let second = spawn {
            map.addIfAbsent(8208, 1)
            secondDone.store(true)
        }
        sleep(Duration.millisecond * 500)

        // Publication is gated on full migration: neither add may return
        // while the stripe mutex is held, and the map stays readable.
        @Assert(!secondDone.load())
        @Expect(map.get(16), Some(1))
        @Expect(map.get(8176), Some(255))
        @Expect(map.size, setupKeys)

        // The blocker releases: both inserters must finish.
        @Assert(waitFlag(secondDone, holdMs + 10000))
        @Assert(waitFlag(firstDone, 10000))
        blocker.get()
        first.get()
        second.get()

        // The resize round completed and the map is consistent and usable.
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
