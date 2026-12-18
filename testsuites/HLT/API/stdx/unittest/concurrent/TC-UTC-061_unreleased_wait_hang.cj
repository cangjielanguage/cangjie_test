/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// TIMEOUT: 30
// EXEC: %compiler %import-cangjie-stdx %cmp_opt %f -o %output --experimental --cj-pct
// RUN-EXEC-3: %run_stdx %run_opt %output %run_args

// TC-UTC-061: a wait nobody releases hangs by design and only the CI timeout exposes it
// Intent: Pin that an unbounded Monitor wait with no notifier is neither detected nor rescued inside the framework — the scenario run never completes, and the only exposure channel is the outer timeout that kills the process; the run completing (or a deadlock verdict firing) means the no-watchdog contract regressed. The pass criterion is the framework's own timeout kill, recorded as exit code 3.
// Spec: stress_testing.md section 5 (no wall-clock watchdog by design); PCT doc deadlock scope (acyclic stalls not tracked)
// Steps:
//   1. Declare: one actor locking a Monitor and waiting unbounded; nobody ever notifies; the run's non-termination is the assertion surface.
//   2. Trigger: run the scenario with a 30-second framework timeout (TIMEOUT directive); the framework kills the hung process tree.
//   3. Assert: the run command exits 3 (RUN-EXEC-3) — the framework's synthetic timeout kill code; any earlier completion would be a false rescue.

import std.sync.*
import stdx.unittest.concurrent.*

main() {
    let r = scenario("no_release_hang").mode(PCT).iterations(5)
        .withState { => Monitor() }
        .actor { s =>
            s.lock()
            s.wait()
            s.unlock()
            0
        }
        .actor { s => 0 }
        .build().run()
    println("nr_passed=${r.passed}")
}
