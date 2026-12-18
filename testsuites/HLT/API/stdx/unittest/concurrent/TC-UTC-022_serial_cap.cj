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
// ASSERT: scan cap_passed=false validations=1
// ASSERT: scan Serializability check requires exhaustive search of all n! permutations.
// ASSERT: scan Current scenario has 11 operations (39916800 permutations), which exceeds the practical limit of 10.

// TC-UTC-022: Serializability refuses histories beyond ten operations
// Intent: Pin that an 11-operation history under Serializability returns a validation error carrying the exact permutation count instead of crashing or starting a factorial search; the error text drifting or the run exploding means the practical-limit guard regressed.
// Spec: PCT doc section 4.3 (Serializability factorial bound)
// Steps:
//   1. Declare: a single actor carrying 11 named add operations over an AtomicInt64 via actorWithOps; the validation result list is the assertion surface.
//   2. Trigger: run 5 iterations in Stress mode with consistencyModel(Serializability); the validator hits the cap on the first validated iteration.
//   3. Assert: scan "cap_passed=false validations=1"; scan the cap error verbatim: "Serializability check requires exhaustive search of all n! permutations." and "Current scenario has 11 operations (39916800 permutations), which exceeds the practical limit of 10." — 11! = 39916800 rendered exactly.

import std.collection.ArrayList
import std.sync.*
import stdx.unittest.concurrent.*

main() {
    let ops0 = ArrayList<Operation<AtomicInt64>>()
    for (i in 0..11) {
        ops0.add(operation<Int64, AtomicInt64>("add${i}") { c => c.fetchAdd(1) })
    }
    let cap = scenario("serial_cap").mode(Stress).consistencyModel(Serializability)
        .iterations(5)
        .withState { => AtomicInt64(0) }
        .actorWithOps(ops0.toArray())
        .verify { c => c.load() == 11 }
        .build().run()
    let cvv = cap.consistencyValidations
    println("cap_passed=${cap.passed} validations=${cvv.size}")
    for (v in cvv) {
        println(v.report().toString())
    }
}
