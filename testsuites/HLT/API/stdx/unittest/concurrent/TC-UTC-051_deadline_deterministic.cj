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
// ASSERT: scan deadline0_passed=false
// ASSERT: scan deadline1_passed=false
// ASSERT: scan deadline2_passed=false

// TC-UTC-051: a too-tight deadline fails deterministically, not by coin flip
// Intent: Pin that the producer-consumer deadline shape (producer's virtual 200ms beats the consumer's 100ms timed wait) fails every run — three consecutive scenario runs in one process all report passed=false; a passing run means the timed wait's deadline handling became nondeterministic.
// Spec: stress_testing.md section 4.5 (deadline_too_tight original form)
// Steps:
//   1. Declare: a Monitor-based Signal state whose producer sleeps 200ms then notifies and whose consumer waits with a 100ms deadline and records the wait result; verify demands notified be true, so the too-tight deadline fails it; the printed verdicts are the assertion surface.
//   2. Trigger: run the scenario three times in one main, 5 iterations each, in PCT mode.
//   3. Assert: scan "deadline0_passed=false", "deadline1_passed=false", "deadline2_passed=false" — three failures, no coin flip.

import std.sync.*
import stdx.unittest.concurrent.*

class Signal {
    let m = Monitor()
    let ready = AtomicBool(false)
    let notified = AtomicBool(false)

    func publishAfter(delay: Duration): Bool {
        sleep(delay)
        m.lock()
        ready.store(true)
        m.notify()
        m.unlock()
        return true
    }

    func awaitReady(timeout: Duration): Bool {
        m.lock()
        let ok = m.wait(timeout: timeout)
        m.unlock()
        notified.store(ok)
        return ok
    }
}

main() {
    for (i in 0..3) {
        let dl = scenario("deadline_too_tight").mode(PCT).iterations(5)
            .withState { => Signal() }
            .actor { s => s.publishAfter(Duration.millisecond * 200) }
            .actor { s => s.awaitReady(Duration.millisecond * 100) }
            .verify { s => s.notified.load() }
            .build().run()
        println("deadline${i}_passed=${dl.passed}")
    }
}
