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
// ASSERT: scan spawnjoin_passed=true
// ASSERT: regex 0 timers, 0 starvations

// TC-UTC-053: a spawned thread's work stays off the schedule
// Intent: Pin that a scenario operation which spawns an unmanaged thread, sleeps inside it, and joins the future from the operation blocks in real time without recording any Timer event — the schedule report shows "0 timers"; a Timer event appearing means unmanaged time leaked into the schedule.
// Spec: intro doc section 2 (spawn inside an operation is unmanaged); PCT doc non-actor thread contract
// Steps:
//   1. Declare: an operation that spawns a thread sleeping 200ms before setting a flag, then joins the future inside the operation (the join is unmediated real time); the printed verdict and the schedule line are the assertion surface.
//   2. Trigger: run 2 iterations in PCT mode and print the recorded schedule.
//   3. Assert: scan "spawnjoin_passed=true"; regex "0 timers, 0 starvations" — no virtual timer entered the schedule; the join's 200ms wall cost is real and deliberately unanchored.

import std.sync.*
import stdx.unittest.concurrent.*

main() {
    let r = scenario("spawn_join_realtime").mode(PCT).iterations(2)
        .withState { => AtomicBool(false) }
        .actor { f =>
            let fut = spawn {
                sleep(Duration.millisecond * 200)
                f.store(true)
            }
            fut.get()
            0
        }
        .verify { f => f.load() }
        .build().run()
    println("spawnjoin_passed=${r.passed}")
    if (let Some(s) <- r.pctSchedule) {
        println("SCHED=${s.report()}")
    }
}
