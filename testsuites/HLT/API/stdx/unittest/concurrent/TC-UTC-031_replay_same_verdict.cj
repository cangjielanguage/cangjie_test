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
// ASSERT: scan replay_passed=false
// ASSERT: scan-not DIVERGED

// TC-UTC-031: replaySchedule reproduces the failing verdict in the same binary
// Intent: Pin that recording a failed PCT schedule and re-running the scenario with replaySchedule fails again identically in the same process, with no DIVERGED marker anywhere in the output; the replay passing or diverging means the record-replay fidelity broke.
// Spec: PCT doc replay contract (guaranteed reproduction); intro doc section 4.1
// Steps:
//   1. Declare: the lost-update counter SUT; the same main records the failing schedule from the first run and replays it through a second scenario build; the printed verdict pair is the assertion surface.
//   2. Trigger: run the recording scenario (500 iterations, pcp 2), then the replay scenario (replaySchedule forces one iteration).
//   3. Assert: scan "first_passed=false" and "replay_passed=false" — identical verdicts; scan-not "DIVERGED" — the replay consumed the recorded events cleanly.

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

main() {
    let result = scenario("lost_update_replay").mode(PCT).priorityChangePoints(2).iterations(500)
        .withState { => Counter() }
        .actor { c => c.increment() }
        .actor { c => c.increment() }
        .verify { c => c.value.load() == 2 }
        .build().run()
    println("first_passed=${result.passed}")
    if (!result.passed) {
        let s = result.pctSchedule.getOrThrow()
        let replayed = scenario("lost_update_replay").mode(PCT).replaySchedule(s)
            .withState { => Counter() }
            .actor { c => c.increment() }
            .actor { c => c.increment() }
            .verify { c => c.value.load() == 2 }
            .build().run()
        println("replay_passed=${replayed.passed}")
    }
}
