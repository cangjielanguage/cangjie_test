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
// ASSERT: scan stress_passed=true

// TC-UTC-010: Correct balanced counter passes under Stress mode
// Intent: Pin that a reset-plus-two-actors-plus-verify scenario with a balanced atomic counter reports passed=true across 100 Stress iterations; the run going red means the Stress engine mis-executes a correct SUT or the verdict plumbing lies.
// Spec: stress_testing.md sections 3-4 (scenario DSL, Stress mode); intro doc section 2 (first scenario walkthrough)
// Steps:
//   1. Declare: scenario("balanced_counter") with .reset zeroing a shared AtomicInt64, two actors doing fetchAdd(+1)/fetchAdd(-1), and .verify asserting the counter returns to zero; the printed verdict line is the assertion mechanism (compiling alone proves nothing).
//   2. Trigger: run the scenario for 100 iterations in default Stress mode and print "stress_passed=<passed>".
//   3. Assert: scan "stress_passed=true" — the balanced SUT must pass every iteration; a false verdict means a Stress engine regression.

import std.sync.*
import stdx.unittest.concurrent.*

main() {
    let counter = AtomicInt64(0)
    let result = scenario("balanced_counter")
        .iterations(100)
        .reset { => counter.store(0) }
        .actor { => counter.fetchAdd(1) }
        .actor { => counter.fetchAdd(-1) }
        .verify { => counter.load() == 0 }
        .build()
        .run()
    println("stress_passed=${result.passed}")
}
