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
// ASSERT: scan IAE=withState can only be called once on a scenario builder

// TC-UTC-090b: a second withState call is rejected
// Intent: Pin that calling withState a second time on a builder that already has actors throws IllegalArgumentException with the verbatim "withState can only be called once on a scenario builder" message; the text drifting or the call succeeding means the single-factory invariant regressed.
// Spec: stress_testing.md builder contract (state factory set once)
// Steps:
//   1. Declare: a builder with withState plus one actor, then a second withState call inside a try block; the caught message is printed.
//   2. Trigger: run the program.
//   3. Assert: scan "IAE=withState can only be called once on a scenario builder" — the second factory is refused.

import std.sync.*
import stdx.unittest.concurrent.*

class C {
    let a = AtomicInt64(0)
}

main() {
    try {
        let b = scenario("late_state").withState { => C() }
        b.actor { c => c.a.fetchAdd(1) }
        b.withState { => C() }
        println("NO_THROW")
    } catch (e: IllegalArgumentException) {
        println("IAE=${e.message}")
    }
}
