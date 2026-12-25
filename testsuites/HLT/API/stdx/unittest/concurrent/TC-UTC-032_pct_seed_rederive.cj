/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC: %compiler %import-cangjie-stdx %cmp_opt %f -o %output --experimental --cj-pct
// RUN-EXEC-PIPE: %run_stdx %run_opt %output %run_args 2>&1 | compare %f
// ASSERT: scan first_passed=false
// ASSERT: scan reseed_passed=false
// ASSERT: scan seed_match=true
// ASSERT: scan sched_match=true

// TC-UTC-032: the printed seed re-derives the identical schedule
// Intent: Pin that the seed recorded on a failed PCT iteration, fed back through .pctSeed, reproduces the same verdict and the byte-identical schedule report line (which embeds the event counters); the schedule differing means the seeded determinism contract broke.
// Spec: PCT doc reproduce-by-seed contract (deterministic schedules)
// Steps:
//   1. Declare: the lost-update counter SUT; the main parses the seed out of the first run's schedule report text (the seed field sits between "seed=" and ","), re-runs with .pctSeed(parsed), and compares the two report strings; the printed booleans are the assertion surface.
//   2. Trigger: run the recording scenario (500 iterations), then the seeded scenario (one iteration, forced).
//   3. Assert: scan "first_passed=false" and "reseed_passed=false" (same verdict); scan "seed_match=true" (the parsed seed reappears in the re-derived report) and "sched_match=true" (the full report lines are equal, event counters included).

import std.convert.*
import std.sync.*
import stdx.unittest.concurrent.*

class Counter {
    let value = AtomicInt64(0)

    func increment(): Int64 {
        let seen = value.load()
        value.store(seen + 1)
        return seen + 1
    }
}

func seedOf(report: String): UInt64 {
    let key = "seed="
    let start = report.indexOf(key)
    if (let Some(s) <- start) {
        let from = s + key.size
        var end = from
        while (end < report.size && report[end] >= 0x30 && report[end] <= 0x39) {
            end += 1
        }
        return UInt64.parse(report[from..end])
    }
    return 0
}

main() {
    let result = scenario("lost_update_seed").mode(PCT).priorityChangePoints(2).iterations(500)
        .withState { => Counter() }
        .actor { c => c.increment() }
        .actor { c => c.increment() }
        .verify { c => c.value.load() == 2 }
        .build().run()
    println("first_passed=${result.passed}")
    if (!result.passed) {
        let s1 = result.pctSchedule.getOrThrow()
        let r1 = s1.report()
        let seed = seedOf(r1)
        let re = scenario("lost_update_seed").mode(PCT).pctSeed(seed)
            .withState { => Counter() }
            .actor { c => c.increment() }
            .actor { c => c.increment() }
            .verify { c => c.value.load() == 2 }
            .build().run()
        println("reseed_passed=${re.passed}")
        if (!re.passed) {
            let s2 = re.pctSchedule.getOrThrow()
            let r2 = s2.report()
            println("seed_match=${r2.contains("seed=${seed}")}")
            println("sched_match=${r1 == r2}")
        }
    }
}
