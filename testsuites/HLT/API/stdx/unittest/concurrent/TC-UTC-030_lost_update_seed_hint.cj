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
// ASSERT: regex \[PCT\] scenario "lost_update_pct" iteration [0-9]+ failed \(seed=[0-9]+\): reproduce with \.pctSeed\([0-9]+\) \(deterministic schedules; use replaySchedule for guaranteed reproduction\)
// ASSERT: scan Ordering: per-actor ordering (------- = barrier, ... = bridge)
// ASSERT: scan ≠ 2 ✗

// TC-UTC-030: the lost update is caught with the seed hint and the mismatch table
// Intent: Pin that a load-store split counter fails under PCT with the exact reproduction hint line, the ordering table header, and a mismatch row whose recorded value deviates from the sequential expectation; any text drifting means the failure-reporting contract regressed.
// Spec: intro doc section 4.1 (lost update walkthrough); PCT doc reproduction hint contract
// Steps:
//   1. Declare: a Counter whose increment reads the atomic then stores seen+1 (two grid points apart); two identical actors and a verify demanding both increments land; the stderr seed hint and the stdout report are the assertion surface.
//   2. Trigger: run 500 iterations with priorityChangePoints(2) in PCT mode; the failure prints the hint line and the report with the mismatch table.
//   3. Assert: scan "pct_passed=false"; regex the hint line shape: iteration number and seed are digits, the rest verbatim ("deterministic schedules; use replaySchedule for guaranteed reproduction"); scan the ordering header; scan "≠ 2 ✗" — the losing actor recorded 1 against the sequential 2.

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
    let result = scenario("lost_update_pct").mode(PCT).priorityChangePoints(2).iterations(500)
        .withState { => Counter() }
        .actor { c => c.increment() }
        .actor { c => c.increment() }
        .verify { c => c.value.load() == 2 }
        .build().run()
    println("pct_passed=${result.passed}")
    if (!result.passed) {
        println(result.report().toString())
    }
}
