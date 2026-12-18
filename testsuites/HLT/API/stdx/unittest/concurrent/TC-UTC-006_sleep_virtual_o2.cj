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
// EXEC: %compiler %import-cangjie-stdx %cmp_opt %f -o %output -O2 --experimental --cj-pct
// RUN-EXEC-PIPE: %run_stdx %run_opt %output %run_args 2>&1 | compare %f

// TC-UTC-006: the sleep reroute fires in both optimization tiers
// Intent: Pin that an actor-body sleep inside a PCT scenario records exactly one Timer event with optimization off AND with O2 optimization on — the reroute swaps the sleep call target at codegen and must survive inlining; the O2 tier losing the timers event means the reroute fell out of the O2 pipeline.
// Spec: PCT doc section 4.4 item 3 (reroute sleep to virtual time)
// Steps:
//   1. Declare: a PCT scenario whose actor sleeps one second before storing a flag; both runs print the verdict and the schedule report line, so the two legs share the assertion set.
//   2. Trigger: compile with optimization off and run; compile again with -O2 and run the same source.
//   3. Assert: both runs scan "sleep_passed=true" and the schedule line regex "1 timers, 0 starvations" — one virtual Timer event, no starvation rescue, in both tiers.

import std.sync.*
import stdx.unittest.concurrent.*

main() {
    let r = scenario("virtual_sleep_o2").mode(PCT).iterations(2)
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
