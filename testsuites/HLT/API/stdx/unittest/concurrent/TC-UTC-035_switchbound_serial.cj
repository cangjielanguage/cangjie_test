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
// ASSERT: scan sb0_passed=true
// ASSERT: scan events=5: 1 switches, 0 pcps

// TC-UTC-035: switchBound(0) yields only the forced inter-actor handoff
// Intent: Pin that a PCT scenario with priorityChangePoints(0) and switchBound(0) runs fully serial except the one forced token handoff between the two actors — the schedule report shows exactly "1 switches, 0 pcps"; extra voluntary switches appearing means the switch bound stopped biting.
// Spec: PCT doc switchBound contract (k = 0 yields fully serial schedules apart from blocking handoffs)
// Steps:
//   1. Declare: the balanced counter SUT with priorityChangePoints(0) (no PCP fires) and switchBound(0) (no voluntary switches); the schedule report line is the assertion surface.
//   2. Trigger: run 20 iterations in PCT mode and print the recorded schedule.
//   3. Assert: scan "sb0_passed=true"; scan "events=5: 1 switches, 0 pcps" — the sole switch is the forced actor handoff, and no PCP fired.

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
    let sb = scenario("sb0_pct").mode(PCT).priorityChangePoints(0).switchBound(0).iterations(20)
        .withState { => Counter() }
        .actor { c => c.increment() }
        .actor { c => c.increment() }
        .verify { c => c.value.load() == 2 }
        .build().run()
    println("sb0_passed=${sb.passed}")
    if (let Some(s) <- sb.pctSchedule) {
        println("SCHED=${s.report()}")
    }
}
