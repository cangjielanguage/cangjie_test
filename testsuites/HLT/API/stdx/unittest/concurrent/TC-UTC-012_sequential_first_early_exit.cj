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
// ASSERT: scan always_passed=false iters=1

// TC-UTC-012: a failing verify stops the run after iteration zero
// Intent: Pin that a verify which is always false ends the scenario after the first iteration with iterationsExecuted equal to 1 even against a one-million-iteration budget; the run burning more than one iteration means the early-exit contract broke.
// Spec: intro doc section 2 (first failure exits early); stress_testing.md section 4
// Steps:
//   1. Declare: a scenario whose verify returns false unconditionally, budget 1000000 iterations; the printed verdict-and-count line is the assertion surface.
//   2. Trigger: run the scenario.
//   3. Assert: scan "always_passed=false iters=1" — exactly one iteration executed.

import std.sync.*
import stdx.unittest.concurrent.*

main() {
    let counter = AtomicInt64(0)
    let always = scenario("always_false")
        .reset { => counter.store(0) }
        .actor { => counter.fetchAdd(1) }
        .verify { => false }
        .iterations(1000000)
        .build().run()
    println("always_passed=${always.passed} iters=${always.iterationsExecuted}")
}
