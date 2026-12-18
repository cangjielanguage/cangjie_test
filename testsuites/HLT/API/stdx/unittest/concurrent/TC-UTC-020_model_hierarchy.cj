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
// ASSERT: scan sc_passed=true
// ASSERT: scan lin_passed=true
// ASSERT: scan ser_passed=true

// TC-UTC-020: a correct SUT passes under all three consistency models
// Intent: Pin that the same correct two-actor atomic counter passes under SequentialConsistency, Linearizability, and Serializability alike — the model hierarchy cannot fail a sequentially correct history; any model rejecting the correct SUT is a validator false positive.
// Spec: PCT doc section 4.3 (ConsistencyModel enum semantics)
// Steps:
//   1. Declare: one balanced two-actor atomic-counter scenario; the model is the only knob that changes between the three runs; the printed verdicts are the assertion surface.
//   2. Trigger: run it three times with .consistencyModel set to SequentialConsistency, Linearizability, and Serializability.
//   3. Assert: scan "sc_passed=true", "lin_passed=true", "ser_passed=true" — the strongest model accepts what the weakest accepts.

import std.sync.*
import stdx.unittest.concurrent.*

main() {
    let sc = scenario("counter_sc").mode(DPOR).consistencyModel(SequentialConsistency).iterations(100)
        .withState { => AtomicInt64(0) }
        .actor { c => c.fetchAdd(1) }
        .actor { c => c.fetchAdd(-1) }
        .verify { c => c.load() == 0 }
        .build().run()
    println("sc_passed=${sc.passed}")

    let lin = scenario("counter_lin").mode(DPOR).consistencyModel(Linearizability).iterations(100)
        .withState { => AtomicInt64(0) }
        .actor { c => c.fetchAdd(1) }
        .actor { c => c.fetchAdd(-1) }
        .verify { c => c.load() == 0 }
        .build().run()
    println("lin_passed=${lin.passed}")

    let ser = scenario("counter_ser").mode(DPOR).consistencyModel(Serializability).iterations(100)
        .withState { => AtomicInt64(0) }
        .actor { c => c.fetchAdd(1) }
        .actor { c => c.fetchAdd(-1) }
        .verify { c => c.load() == 0 }
        .build().run()
    println("ser_passed=${ser.passed}")
}
