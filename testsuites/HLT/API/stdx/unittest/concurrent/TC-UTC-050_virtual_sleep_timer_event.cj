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
// ASSERT: scan sleep_passed=true
// ASSERT: regex 1 timers, 0 starvations

// TC-UTC-050: an actor sleep records exactly one virtual Timer event
// Intent: Pin that a PCT scenario whose actor sleeps before storing a flag passes and its schedule report carries exactly "1 timers, 0 starvations" — the sleep became one deterministic timer decision; the timers count drifting or the run failing means the virtual-timer plumbing regressed. The wall time equals the nominal sleep duration in the current implementation (the virtual clock does not compress idle wall time), so the wall cost is deliberately not anchored.
// Spec: PCT doc virtual time contract (sleep expiry is a deterministic Timer event)
// Steps:
//   1. Declare: a PCT scenario with one sleeping actor and a verify on the stored flag; the schedule report line is the assertion surface.
//   2. Trigger: run 2 iterations; each iteration's sleep is one armed virtual timer.
//   3. Assert: scan "sleep_passed=true"; regex "1 timers, 0 starvations" in the printed schedule line — the recorded schedule is the second iteration's, with one Timer event and no rescue.

import std.sync.*
import stdx.unittest.concurrent.*

main() {
    let r = scenario("virtual_sleep").mode(PCT).iterations(2)
        .withState { => AtomicBool(false) }
        .actor { f =>
            sleep(Duration.second * 1)
            f.store(true)
            0
        }
        .verify { f => f.load() }
        .build().run()
    println("sleep_passed=${r.passed}")
    if (let Some(s) <- r.pctSchedule) {
        println("SCHED=${s.report()}")
    }
}
