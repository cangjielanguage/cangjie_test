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
// ASSERT: scan final_data=2 final_atomic=2 ok=true
// ASSERT: scan parity_passed=true
// EXEC: %compiler %import-cangjie-stdx %cmp_opt %f -o %output --experimental
// RUN-EXEC-PIPE: %run_stdx %run_opt %output %run_args 2>&1 | compare %f

// TC-UTC-080: the flag changes scheduling visibility, not semantics
// Intent: Pin that the same mutex-plus-atomic stress scenario compiled with and without --cj-pct produces identical output and verdicts — the mirror remap must be semantics-preserving; any divergence between the two legs means the mirror drifted from std.sync.
// Spec: PCT doc section 4.4 item 2 (same semantics, plus scheduling decisions); dfx comparison doc parity contract
// Steps:
//   1. Declare: a stress scenario where two actors each lock a Mutex, bump a plain field, and bump an AtomicInt64; the verify prints the final values and the verdict; both legs share the assertion set because parity means identical outputs.
//   2. Trigger: compile with --cj-pct and run; compile the same source without --cj-pct and run.
//   3. Assert: both runs scan "final_data=2 final_atomic=2 ok=true" and "parity_passed=true" — zero drift between the instrumented and plain legs.

import std.sync.*
import stdx.unittest.concurrent.*

class Shared {
    let m = Mutex()
    var data = 0
    let atomic = AtomicInt64(0)
}

main() {
    let s = Shared()
    let result = scenario("sync_parity")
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
