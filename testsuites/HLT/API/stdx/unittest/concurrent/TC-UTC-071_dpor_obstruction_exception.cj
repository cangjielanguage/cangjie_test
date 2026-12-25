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
// ASSERT: scan [PCT] actor 1: 10000 consecutive grid checks without an operation boundary; obstruction detected — throwing ObstructionDetectedException (the operation waits for a frozen peer the guide never runs; it gives up after the bounded wait instead of fair-yielding)
// ASSERT: scan obs_passed=false
// ASSERT: scan rescues=1

// TC-UTC-071: ThrowObstruction ends the obstructed operation with the bounded-wait exception
// Intent: Pin that a spin-on-peer operation under DPOR with ThrowObstruction trips the default 10000-poll threshold, prints the verbatim obstruction line naming actor 1 and the threshold, and the scenario fails with the exploration counting exactly one rescue; the line drifting or the run passing means the obstruction policy regressed.
// Spec: PCT doc obstruction policy contract (ThrowObstruction); stress_testing.md section 4.6
// Steps:
//   1. Declare: the SpinChannel SUT with default ThrowObstruction; the exception fields surface through the scheduler line (actor id, threshold) and the exploration stats (rescues); both prints are the assertion surfaces.
//   2. Trigger: run 20 schedules in DPOR mode; the first obstructed schedule stops the exploration.
//   3. Assert: scan the verbatim obstruction line (actor 1, 10000 checks, the bounded-wait tail); scan "obs_passed=false"; scan "rescues=1" in the exploration stats.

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
    let obs = scenario("spin_dpor").mode(DPOR).consistencyModel(NoValidation)
        .obstructionPolicy(ThrowObstruction).iterations(20)
        .withState { => SpinChannel() }
        .actor { s => s.publish(1) }
        .actor { s => s.consume() }
        .verify { s => s.consumed.load() }
        .build().run()
    let d = obs.dporReport.getOrThrow()
    println("obs_passed=${obs.passed} rescues_in_stats=${d.stats.contains("rescues=1")}")
    println(d.stats)
}
