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
// ASSERT: scan captured_passed=true validations=0

// TC-UTC-023: captured state without reset attaches no validator
// Intent: Pin that a scenario whose state is a bare closure capture with neither withState nor reset runs with an empty consistencyValidations list — the framework deliberately skips the validator because re-executing operations onto un-reset shared state would produce spurious failures; a validator attaching here means the state-shape detection regressed.
// Spec: stress_testing.md section 4 (validator preconditions); PCT doc section 4.3 NoValidation note
// Steps:
//   1. Declare: a captured AtomicInt64 balanced by two actors with a passing verify; the validation list size printed alongside the verdict is the assertion surface.
//   2. Trigger: run 10 Stress iterations.
//   3. Assert: scan "captured_passed=true validations=0" — green run, empty validation list.

import std.sync.*
import stdx.unittest.concurrent.*

main() {
    let c = AtomicInt64(0)
    let cap = scenario("captured_no_validator")
        .actor { => c.fetchAdd(1) }
        .actor { => c.fetchAdd(-1) }
        .verify { => c.load() == 0 }
        .iterations(10)
        .build().run()
    let cv = cap.consistencyValidations
    println("captured_passed=${cap.passed} validations=${cv.size}")
}
