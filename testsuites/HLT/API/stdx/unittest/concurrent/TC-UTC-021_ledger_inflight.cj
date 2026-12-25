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
// ASSERT: scan ledger_passed=false
// ASSERT: scan Ordering: per-actor ordering (------- = barrier, ... = bridge)
// ASSERT: regex op_0: true ✓   op_0: [0-9]+ ≠ 400 ✗

// TC-UTC-021: the validator catches in-flight funds behind a correct final state
// Intent: Pin that a transfer whose debit and credit are separate atomic steps is caught by the consistency validator even though the final totals are correct: the observer actor interleaves between the two steps and records an inflated total, and the report renders the ordering header with the mismatch row; the validator passing the inflated history means the reorder check regressed.
// Spec: stress_testing.md section 4.2 (ledger original form)
// Steps:
//   1. Declare: a Ledger state with checking and savings atomics; one actor transfers 60 in two steps, the other reads the total; verify only requires the checking balance to stay non-negative so the verdict rides on the validator.
//   2. Trigger: run 50 schedules in DPOR mode (deterministic exploration finds the interleaved schedule); the report prints on failure.
//   3. Assert: scan "ledger_passed=false"; scan the sequential-consistency ordering header "Ordering: per-actor ordering (------- = barrier, ... = bridge)"; regex-match the mismatch row "op_0: true ✓   op_0: <recorded> ≠ 400 ✗" — the observer's recorded total deviates from the sequential 400.

import std.sync.*
import stdx.unittest.concurrent.*

class Ledger {
    let checking = AtomicInt64(200)
    let savings = AtomicInt64(200)

    func transfer(amount: Int64): Bool {
        let c = checking.load()
        checking.store(c - amount)
        let s = savings.load()
        savings.store(s + amount)
        return true
    }

    func total(): Int64 {
        return checking.load() + savings.load()
    }
}

main() {
    let led = scenario("ledger").mode(DPOR).iterations(50)
        .withState { => Ledger() }
        .actor { l => l.transfer(60) }
        .actor { l => l.total() }
        .verify { l => l.checking.load() >= 0 }
        .build().run()
    println("ledger_passed=${led.passed}")
    if (!led.passed) {
        println(led.report().toString())
    }
}
