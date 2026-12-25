/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// TIMEOUT: 45
// EXEC: %compiler %import-cangjie-stdx %cmp_opt %f -o %output --experimental --cj-pct
// RUN-EXEC-3: %run_stdx %run_opt %output %run_args

// TC-UTC-072: an unbounded spin under a state factory hangs the validator by design
// Intent: Pin that withState plus an unbounded-spin operation hangs the run — the scheduler first throws the obstruction (its line appears in the process output), then the auto validator sequentially re-executes the spinning operation against fresh state and never terminates; the framework carries no watchdog for this by design and only the outer timeout exposes it. The pass criterion is the framework's timeout kill, recorded as exit code 3.
// Spec: stress_testing.md section 5 (unbounded spin kills the validator, measured at 45s); PCT doc validator re-execution contract
// Steps:
//   1. Declare: the SpinChannel SUT with withState (auto validator attached) and ThrowObstruction; the run's non-termination after the obstruction line is the assertion surface.
//   2. Trigger: run the scenario with a 45-second framework timeout; the obstruction fires, then the validator hangs re-executing the spin.
//   3. Assert: the run command exits 3 (RUN-EXEC-3) — the timeout kill; any completion would mean the validator escaped the spin.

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
    let r = scenario("spin_hang").mode(DPOR).obstructionPolicy(ThrowObstruction).iterations(20)
        .withState { => SpinChannel() }
        .actor { s => s.publish(1) }
        .actor { s => s.consume() }
        .verify { s => s.consumed.load() }
        .build().run()
    println("hang_passed=${r.passed}")
}
