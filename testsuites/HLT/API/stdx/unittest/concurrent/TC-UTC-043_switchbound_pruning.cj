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
// ASSERT: scan sb0_passed=true schedules=1 exhausted=false depthPruned=true
// ASSERT: scan sbu_passed=false schedules=2 exhausted=false depthPruned=false

// TC-UTC-043: the switch bound prunes depth and releasing it restores completeness
// Intent: Pin that DPOR with switchBound(0) explores one schedule and reports depthPruned=true with exhausted=false, while the unbounded switchBound(-1) run on the same SUT explores both schedules to exhaustion with depthPruned=false and fails on the lost update; the bound not pruning (or the unbounded run staying incomplete) means the depth-bound semantics regressed.
// Spec: PCT doc switchBound contract (DPOR depth-bound analogue)
// Steps:
//   1. Declare: the lost-update counter SUT run twice in one main, differing only in switchBound; the printed verdict-plus-counter lines are the assertion surface.
//   2. Trigger: run with switchBound(0) (the serial schedule alone passes because the failing interleaving needs a switch), then with switchBound(-1) (unbounded; the failing schedule is reached).
//   3. Assert: scan "sb0_passed=true schedules=1 exhausted=false depthPruned=true"; scan "sbu_passed=false schedules=2 exhausted=false depthPruned=false" (the exploration stops at the first failure, so exhausted stays false; depthPruned=false and two schedules pin the released bound).

import std.sync.*
import stdx.unittest.concurrent.*

class Counter {
    let value = AtomicInt64(0)

    func increment(): Int64 {
        let seen = value.load()
        value.store(seen + 1)
        return seen + 1
    }
}

main() {
    let sb = scenario("sb0_dpor").mode(DPOR).switchBound(0).iterations(100)
        .withState { => Counter() }
        .actor { c => c.increment() }
        .actor { c => c.increment() }
        .verify { c => c.value.load() == 2 }
        .build().run()
    let d1 = sb.dporReport.getOrThrow()
    println("sb0_passed=${sb.passed} schedules=${d1.schedulesExplored} exhausted=${d1.exhausted} depthPruned=${d1.depthPruned}")

    let su = scenario("sbu_dpor").mode(DPOR).switchBound(-1).iterations(100)
        .withState { => Counter() }
        .actor { c => c.increment() }
        .actor { c => c.increment() }
        .verify { c => c.value.load() == 2 }
        .build().run()
    let d2 = su.dporReport.getOrThrow()
    println("sbu_passed=${su.passed} schedules=${d2.schedulesExplored} exhausted=${d2.exhausted} depthPruned=${d2.depthPruned}")
}
