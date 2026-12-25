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
// ASSERT: scan [PCT] actor 0: 10000 consecutive grid checks without an operation boundary; switching to fair scheduling (the operation likely waits for a frozen peer — obstruction freedom violated, e.g. a spin on an in-flight producer)
// ASSERT: scan fairfirst_passed=true

// TC-UTC-070: the starvation rescue switches to fair scheduling and completes the scenario
// Intent: Pin that a spin-on-peer operation trips the 10000-consecutive-grid-check threshold, prints the verbatim fair-scheduling rescue line, and the scenario still completes with passed=true — liveness is rescued, not abandoned; the message drifting or the scenario failing means the rescue path regressed.
// Spec: stress_testing.md section 4.6 (SpinChannel original form); PCT doc starvation rescue contract
// Steps:
//   1. Declare: a SpinChannel whose consumer actor is declared first and spins unbounded on the published flag; under DPOR with YieldFairly the first explored schedule runs the consumer alone, so the spin is reached deterministically; the rescue line and the verdict are the assertion surfaces.
//   2. Trigger: run a single-schedule budget (iterations(1)) in DPOR mode; the serial schedule spins, trips the threshold, and the fair yield lets the producer publish.
//   3. Assert: scan the verbatim rescue line "[PCT] actor 0: 10000 consecutive grid checks ... switching to fair scheduling (...a spin on an in-flight producer)"; scan "fairfirst_passed=true" — the fair yield let the producer run and the scenario completed.



import std.sync.*
import stdx.unittest.concurrent.*

class SpinChannel {
    let slot = AtomicInt64(0)
    let published = AtomicBool(false)
    let consumed = AtomicBool(false)

    func publish(v: Int64): Bool {
        slot.store(v)
        published.store(true)
        return true
    }

    func consume(): Int64 {
        while (!published.load()) { }
        consumed.store(true)
        return slot.load()
    }
}

main() {
    let r = scenario("spin_fair_first").mode(DPOR).consistencyModel(NoValidation)
        .obstructionPolicy(YieldFairly).iterations(1)
        .withState { => SpinChannel() }
        .actor { s => s.consume() }
        .actor { s => s.publish(1) }
        .build().run()
    let d = r.dporReport.getOrThrow()
    println("fairfirst_passed=${r.passed} schedules=${d.schedulesExplored} exhausted=${d.exhausted}")
}
