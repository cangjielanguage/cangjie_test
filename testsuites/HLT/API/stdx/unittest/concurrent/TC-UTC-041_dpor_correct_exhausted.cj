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
// ASSERT: scan ok_passed=true schedules=2 exhausted=true

// TC-UTC-041: a correct counter exhausts the space as a proof of absence
// Intent: Pin that the correct balanced two-actor counter explores exactly two schedules and reports exhausted=true with passed=true — the exploration completed and the SUT is proven correct for that space; non-exhaustion or failure means the completeness contract broke.
// Spec: PCT doc section 4.1 (exhaustion equals proof)
// Steps:
//   1. Declare: the balanced counter SUT; the printed verdict plus counters are the assertion surface.
//   2. Trigger: run with a 100-schedule budget in DPOR mode.
//   3. Assert: scan "ok_passed=true schedules=2 exhausted=true" — two orderings explored, both pass.

import std.sync.*
import stdx.unittest.concurrent.*

main() {
    let ok = scenario("ok_dpor").mode(DPOR).iterations(100)
        .withState { => AtomicInt64(0) }
        .actor { c => c.fetchAdd(1) }
        .actor { c => c.fetchAdd(-1) }
        .verify { c => c.load() == 0 }
        .build().run()
    let d = ok.dporReport.getOrThrow()
    println("ok_passed=${ok.passed} schedules=${d.schedulesExplored} exhausted=${d.exhausted}")
}
