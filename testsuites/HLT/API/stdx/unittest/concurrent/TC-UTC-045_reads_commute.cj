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
// ASSERT: scan reads_passed=true schedules=1 exhausted=true

// TC-UTC-045: pure reads of the same atomic generate no backtrack points
// Intent: Pin that two actors purely loading the same atomic explore exactly one schedule class and exhaust — reads never conflict, so the dependency oracle has nothing to reverse; a second schedule appearing means the read-independence rule regressed.
// Spec: PCT doc DPOR dependency contract (reads commute)
// Steps:
//   1. Declare: two actors each performing a single load on the same AtomicInt64 state; the printed verdict-plus-counters line is the assertion surface.
//   2. Trigger: run with a 100-schedule budget in DPOR mode.
//   3. Assert: scan "reads_passed=true schedules=1 exhausted=true" — one class, exhausted.

import std.sync.*
import stdx.unittest.concurrent.*

main() {
    let rc = scenario("read_commute").mode(DPOR).iterations(100)
        .withState { => AtomicInt64(7) }
        .actor { c => c.load() }
        .actor { c => c.load() }
        .build().run()
    let d = rc.dporReport.getOrThrow()
    println("reads_passed=${rc.passed} schedules=${d.schedulesExplored} exhausted=${d.exhausted}")
}
