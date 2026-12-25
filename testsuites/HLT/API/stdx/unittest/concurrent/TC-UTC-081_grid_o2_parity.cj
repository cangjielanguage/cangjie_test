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
// ASSERT: scan pct_passed=false
// ASSERT: regex gridPoints=[1-9]
// EXEC: %compiler %import-cangjie-stdx %cmp_opt %f -o %output -O2 --experimental --cj-pct
// RUN-EXEC-PIPE: %run_stdx %run_opt %output %run_args 2>&1 | compare %f

// TC-UTC-081: the PCT grid works in both optimization tiers
// Intent: Pin that the lost-update SUT fails under PCT with a schedule carrying a positive gridPoints count, compiled with optimization off AND with O2 optimization on — grid dispatch is codegen-level and must survive optimization; the O2 tier losing grid points means the instrumentation fell out of the optimized pipeline.
// Spec: PCT doc section 4.4 item 1 (grid point after every atomic op)
// Steps:
//   1. Declare: the lost-update counter SUT run twice — once per tier — printing the failing schedule each time; both legs share the assertion set.
//   2. Trigger: compile with optimization off and run (500 iterations, pcp 2); compile with -O2 and run.
//   3. Assert: both runs scan "pct_passed=false" and regex "gridPoints=<positive>" in the failing schedule — the atomic-level switch points exist in both tiers.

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
    let result = scenario("lu_grid").mode(PCT).priorityChangePoints(2).iterations(500)
        .withState { => Counter() }
        .actor { c => c.increment() }
        .actor { c => c.increment() }
        .verify { c => c.value.load() == 2 }
        .build().run()
    println("pct_passed=${result.passed}")
    if (!result.passed) {
        if (let Some(s) <- result.pctSchedule) {
            println("SCHED=${s.report()}")
        }
    }
}
