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
// ASSERT: scan IAE=A replay schedule runs exactly one iteration; do not combine replaySchedule(...) with iterations(n > 1)

// TC-UTC-090d: replaySchedule combined with a larger iteration budget is rejected
// Intent: Pin that calling iterations(n > 1) on a builder that already carries replaySchedule throws IllegalArgumentException with the verbatim one-iteration message; the text drifting or the combination succeeding means the single-iteration invariant regressed.
// Spec: PCT doc replay contract (a replay runs exactly one iteration)
// Steps:
//   1. Declare: a recording PCT run of the lost-update SUT produces a schedule; the main then builds a replay builder and calls iterations(4) inside a try block; the caught message is printed.
//   2. Trigger: run the program (the recording run fails, the replay builder raises at iterations).
//   3. Assert: scan "IAE=A replay schedule runs exactly one iteration; do not combine replaySchedule(...) with iterations(n > 1)" verbatim.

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
    let first = scenario("rep_iter_first").mode(PCT).priorityChangePoints(2).iterations(500)
        .withState { => Counter() }
        .actor { c => c.increment() }
        .actor { c => c.increment() }
        .verify { c => c.value.load() == 2 }
        .build().run()
    println("first_passed=${first.passed}")
    if (!first.passed) {
        let sched = first.pctSchedule.getOrThrow()
        try {
            let b = scenario("rep_iter_second").mode(PCT).replaySchedule(sched)
            b.iterations(4)
            println("NO_THROW")
        } catch (e: IllegalArgumentException) {
            println("IAE=${e.message}")
        }
    }
}
