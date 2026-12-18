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
// ASSERT: scan lu_passed=false schedules=2 exhausted=false deadlocked=false

// TC-UTC-040: DPOR hits the lost update deterministically in two schedules
// Intent: Pin that the load-store split counter fails under DPOR with exactly schedules=2, exhausted=false, deadlocked=false — the exploration stops at the first failing schedule and the counters match the documented measurement; the numbers drifting means the POP exploration changed shape.
// Spec: PCT doc section 4.1 (DPOR lost update measurement)
// Steps:
//   1. Declare: the lost-update counter SUT; the printed verdict plus exploration counters are the assertion surface.
//   2. Trigger: run with a 100-schedule budget in DPOR mode.
//   3. Assert: scan "lu_passed=false schedules=2 exhausted=false deadlocked=false" — one line, all four facts.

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
    let lu = scenario("lu_dpor").mode(DPOR).iterations(100)
        .withState { => Counter() }
        .actor { c => c.increment() }
        .actor { c => c.increment() }
        .verify { c => c.value.load() == 2 }
        .build().run()
    let d = lu.dporReport.getOrThrow()
    println("lu_passed=${lu.passed} schedules=${d.schedulesExplored} exhausted=${d.exhausted} deadlocked=${d.deadlocked}")
}
