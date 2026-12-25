/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC: %compiler %import-cangjie-stdx %cmp_opt %f -o %output --incremental-compile --experimental
// RUN-EXEC-PIPE: %run_stdx %run_opt %output %run_args 2>&1 | compare %f
// ASSERT: scan parity_passed=true
// EXEC: %compiler %import-cangjie-stdx %cmp_opt %f -o %output --incremental-compile --experimental --cj-pct
// RUN-EXEC-PIPE: %run_stdx %run_opt %output %run_args 2>&1 | compare %f

// TC-UTC-007: incremental compile cache survives a flag-only change
// Intent: Pin that compiling the same source twice with --incremental-compile — first without --cj-pct, then adding only --cj-pct — produces two binaries that both pass the same stress scenario, with no cache-mismatch crash; a red second leg means the incremental cache poisoned the flag combination.
// Spec: PCT doc section 4.4 (the flag is deliberately outside the module reuse key)
// Steps:
//   1. Declare: a mutex-plus-atomic stress scenario whose verify prints "final_data=2 final_atomic=2 ok=true" then the verdict; both legs share the assertion set because parity means identical outputs.
//   2. Trigger: compile once without --cj-pct, run it; compile again adding only --cj-pct, run it.
//   3. Assert: both runs scan "parity_passed=true" — identical verdicts from the cache-carrying and flag-carrying binaries.

import std.sync.*
import stdx.unittest.concurrent.*

class Shared {
    let m = Mutex()
    var data = 0
    let atomic = AtomicInt64(0)
}

main() {
    let s = Shared()
    let result = scenario("sync_parity_inc")
        .iterations(50)
        .reset {
            s.m.lock()
            s.data = 0
            s.m.unlock()
            s.atomic.store(0)
        }
        .actor { _ =>
            s.m.lock()
            s.data += 1
            s.m.unlock()
            s.atomic.fetchAdd(1)
        }
        .actor { _ =>
            s.m.lock()
            s.data += 1
            s.m.unlock()
            s.atomic.fetchAdd(1)
        }
        .verify { _ =>
            let ok = s.data == 2 && s.atomic.load() == 2
            println("final_data=${s.data} final_atomic=${s.atomic.load()} ok=${ok}")
            ok
        }
        .build()
        .run()
    println("parity_passed=${result.passed}")
}
