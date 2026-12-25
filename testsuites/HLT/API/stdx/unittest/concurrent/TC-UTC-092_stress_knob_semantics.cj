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
// ASSERT: scan stress_knobs_passed=true

// TC-UTC-092: PCT and DPOR knobs are accepted no-ops in Stress mode
// Intent: Pin that priorityChangePoints, switchBound, starvationThreshold, obstructionPolicy, and sleepCharMode set on a Stress-mode builder are accepted without effect (the balanced scenario passes); a knob throwing in Stress means the mode applicability table drifted. The setters' range checks still apply in Stress, so only valid values are exercised here.
// Spec: stress_testing.md knob table (Stress column unmeasured); PCT doc mode applicability notes
// Steps:
//   1. Declare: the balanced counter SUT with all five knobs set on the Stress builder; the printed verdict is the assertion surface.
//   2. Trigger: run 20 Stress iterations with the knobs.
//   3. Assert: scan "stress_knobs_passed=true" — knobs accepted, no effect on the Stress engine.

import std.sync.*
import stdx.unittest.concurrent.*

class C {
    let a = AtomicInt64(0)
}

main() {
    let sk = scenario("stress_knobs").mode(Stress)
        .priorityChangePoints(2).switchBound(0).starvationThreshold(100)
        .obstructionPolicy(YieldFairly).sleepCharMode(Off)
        .iterations(20)
        .withState { => C() }
        .actor { c => c.a.fetchAdd(1) }
        .actor { c => c.a.fetchAdd(-1) }
        .verify { c => c.a.load() == 0 }
        .build().run()
    println("stress_knobs_passed=${sk.passed}")
}
