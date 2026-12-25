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
// ASSERT: scan IAE=At least one actor is required.

// TC-UTC-090a: build without actors is rejected
// Intent: Pin that a scenario built with a state factory but zero actors throws IllegalArgumentException with the verbatim "At least one actor is required." message; the text drifting or the build succeeding means the empty-scenario guard regressed.
// Spec: stress_testing.md builder contract (at least one actor)
// Steps:
//   1. Declare: a try block around build().run() with no actor registered; the caught message is printed; the printed line is the assertion surface.
//   2. Trigger: run the program.
//   3. Assert: scan "IAE=At least one actor is required." — the guard fired with the exact message.

import std.sync.*
import stdx.unittest.concurrent.*

main() {
    try {
        let r = scenario("no_actor")
            .withState { => AtomicInt64(0) }
            .build()
            .run()
        println("NO_THROW passed=${r.passed}")
    } catch (e: IllegalArgumentException) {
        println("IAE=${e.message}")
    }
}
