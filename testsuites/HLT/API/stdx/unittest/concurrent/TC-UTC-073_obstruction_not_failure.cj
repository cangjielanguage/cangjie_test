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
// ASSERT: scan obn_passed=true
// ASSERT: scan rescues=1

// TC-UTC-073: an obstruction under NoValidation without verify is not a failure
// Intent: Pin that a DPOR run with NoValidation and no verify still reports passed=true when its schedule hits the ThrowObstruction rescue — the obstruction ends the operation as a bounded wait but nothing fails, and the exploration stats count the rescue; the run failing (or the rescue not counted) means the obstruction-to-verdict plumbing regressed.
// Spec: PCT doc obstruction policy contract (the user asserts results themselves under NoValidation)
// Steps:
//   1. Declare: the SpinChannel SUT with NoValidation and no verify, budget 2 schedules; the verdict line and the stats line are the assertion surfaces.
//   2. Trigger: run 2 schedules in DPOR mode; the obstructed schedule ends with the bounded wait and the exploration moves on.
//   3. Assert: scan "obn_passed=true"; scan "rescues=1" in the stats — the rescue counted, the verdict stayed green.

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
    let obn = scenario("spin_nov").mode(DPOR).consistencyModel(NoValidation)
        .obstructionPolicy(ThrowObstruction).iterations(2)
        .withState { => SpinChannel() }
        .actor { s => s.publish(1) }
        .actor { s => s.consume() }
        .build().run()
    let d = obn.dporReport.getOrThrow()
    let s = d.stats
    println("obn_passed=${obn.passed}")
    println("stats=${s}")
}
