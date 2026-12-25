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
// ASSERT: scan after_passed=true

// TC-UTC-093: the after block runs after the actors join and before verify
// Intent: Pin that the after block executes once per iteration on the orchestrator thread with the actors already joined and verify still ahead of it — verify sees the state the after block left behind; verify observing a stale flag (the block ran after verify, or not at all) means the post-block ordering regressed.
// Spec: intro doc section 1 (per-iteration anatomy: reset -> actors -> after -> verify); stress doc builder reference (sequential post-block on the orchestrator thread, receives the per-iteration state)
// Steps:
//   1. Declare: an AfterBox state with an atomic counter, an observed snapshot and an afterRan flag; two actors each fetchAdd(1) and return the constant 0; the after block snapshots the counter into observed and sets afterRan; verify demands afterRan AND observed == 2; the printed verdict is the assertion mechanism.
//   2. Trigger: run 3 iterations with the typed-state builder (after block configured after the actors, before verify).
//   3. Assert: scan "after_passed=true" — every iteration's verify can only pass if the after block ran between the actor join and the verify call in that iteration.

import std.sync.*
import stdx.unittest.concurrent.*

class AfterBox {
    let n = AtomicInt64(0)
    let observed = AtomicInt64(-1)
    let afterRan = AtomicBool(false)
}

main(): Int64 {
    let r = scenario("after_ordering").iterations(3)
        .withState { => AfterBox() }
        .actor { s =>
            s.n.fetchAdd(1)
            0
        }
        .actor { s =>
            s.n.fetchAdd(1)
            0
        }
        .after { s =>
            s.observed.store(s.n.load())
            s.afterRan.store(true)
        }
        .verify { s => s.afterRan.load() && s.observed.load() == 2 }
        .build().run()
    println("after_passed=${r.passed}")
    if (r.passed) {
        return 0
    }
    return 1
}
