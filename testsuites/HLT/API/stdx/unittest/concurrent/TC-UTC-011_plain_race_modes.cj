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
// ASSERT: scan race_passed=false
// ASSERT: scan validations=0
// ASSERT: scan pct_plain_passed=true
// ASSERT: scan dpor_plain_passed=true exhausted=true

// TC-UTC-011: plain-memory race is Stress-reachable and scheduler-invisible
// Intent: Pin that a bare-field race with no synchronization point is caught by Stress verify (passed=false with no consistency validator attached), while the same SUT passes under PCT and under DPOR with an exhausted exploration — the token protocol has no decision point inside the race, so the scheduler modes cannot see it; Stress failing to catch or a scheduler mode reporting failure means the reachability contract broke.
// Spec: PCT doc section 3 mode table (plain-memory interleavings row)
// Steps:
//   1. Declare: a fresh captured Plain state per leg (bare Int64 field, two actors looping 1000 increments and decrements over it, verify asserting zero); the captured state has neither withState nor reset so no validator is built, and per-leg instances keep the legs independent.
//   2. Trigger: Stress run with a 100000-iteration budget (the drift compounds within the first iterations), then a 200-iteration PCT run and a 100-iteration DPOR run of the same SUT.
//   3. Assert: scan "race_passed=false" and "validations=0" (Stress caught the net effect, no validator), scan "pct_plain_passed=true", scan "dpor_plain_passed=true exhausted=true" (the dependency oracle sees independent segments).

import std.sync.*
import stdx.unittest.concurrent.*

class Plain {
    var counter: Int64 = 0
}

var raceState = Plain()
var pctState = Plain()
var dporState = Plain()

main() {
    let race = scenario("plain_race")
        .actor { => for (_ in 0..1000) { raceState.counter += 1 } }
        .actor { => for (_ in 0..1000) { raceState.counter -= 1 } }
        .verify { => raceState.counter == 0 }
        .iterations(100000)
        .build().run()
    let rv = race.consistencyValidations
    println("race_passed=${race.passed} validations=${rv.size}")

    let p = scenario("plain_race_pct").mode(PCT)
        .actor { => for (_ in 0..1000) { pctState.counter += 1 } }
        .actor { => for (_ in 0..1000) { pctState.counter -= 1 } }
        .verify { => pctState.counter == 0 }
        .iterations(200)
        .build().run()
    println("pct_plain_passed=${p.passed}")

    let d = scenario("plain_race_dpor").mode(DPOR)
        .actor { => for (_ in 0..1000) { dporState.counter += 1 } }
        .actor { => for (_ in 0..1000) { dporState.counter -= 1 } }
        .verify { => dporState.counter == 0 }
        .iterations(100)
        .build().run()
    let dd = d.dporReport.getOrThrow()
    println("dpor_plain_passed=${d.passed} exhausted=${dd.exhausted}")
}
