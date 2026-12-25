/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// DEPENDENCE: utc004_dpor_helper.cj
// EXEC: %compiler %import-cangjie-stdx %cmp_opt %f -o %output
// RUN-EXEC-PIPE-1: %run_stdx %run_opt %output %run_args 2>&1 | compare %f
// ASSERT: scan PCT mode requires the test binary to be compiled with --cj-pct
// ASSERT: scan blocking inside actor operations is invisible to the scheduler
// EXEC: %compiler %import-cangjie-stdx %cmp_opt utc004_dpor_helper.cj -o %output
// RUN-EXEC-PIPE-1: %run_stdx %run_opt %output %run_args 2>&1 | compare %f

// TC-UTC-004: uninstrumented binary refuses PCT and DPOR activation with the same guard
// Intent: Pin that a binary compiled without --cj-pct exits nonzero with the verbatim activation guard when a PCT-mode scenario runs, and that a DPOR-mode scenario on the same uninstrumented binary prints the identical guard (both windows share the activation contract); the text drifting or the run hanging means the guard regressed into a silent hang.
// Spec: intro doc section 2 (activation error, verified verbatim); PCT doc section 4.4
// Steps:
//   1. Declare: two sources — this file runs mode(PCT), the helper runs mode(DPOR); both compile with the package flags but without --cj-pct; the merged stderr of each run is the assertion surface.
//   2. Trigger: compile and run each source; each run throws the activation exception before any actor starts.
//   3. Assert: each run's output scan-matches "PCT mode requires the test binary to be compiled with --cj-pct" and "blocking inside actor operations is invisible to the scheduler" — the identical guard for both modes; each run exits 1 (RUN-EXEC-PIPE-1, left side).

import std.sync.*
import stdx.unittest.concurrent.*

main() {
    let r = scenario("guard_pct").mode(PCT).iterations(10)
        .withState { => AtomicInt64(0) }
        .actor { c => c.fetchAdd(1) }
        .actor { c => c.fetchAdd(-1) }
        .verify { c => c.load() == 0 }
        .build().run()
    println("guard_passed=${r.passed}")
}
