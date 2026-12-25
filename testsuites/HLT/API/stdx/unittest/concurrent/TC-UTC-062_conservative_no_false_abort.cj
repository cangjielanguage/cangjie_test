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
// ASSERT: scan try_passed=true
// ASSERT: scan timed_passed=true

// TC-UTC-062: tryLock and timed acquisitions never trigger false cycle aborts
// Intent: Pin that a tryLock-based critical section (losers skip) and a timed Monitor acquisition both run 50 PCT iterations with no DEADLOCKED verdict and no false abort — the wait-for graph stays conservative (try-success holders and timed waits carry no tracked edge); any false abort or failure means the conservative guarantee broke.
// Spec: PCT doc deadlock detection contract (deliberately conservative, false negatives allowed, false aborts not)
// Steps:
//   1. Declare: two actors racing a tryLock (each attempt records a win only on success) and a Monitor-based timed acquisition pair; NoValidation keeps the validator out of the timed leg because the wait's recorded result depends on the interleaving; the printed verdicts are the assertion surfaces.
//   2. Trigger: run both scenarios 50 iterations each in PCT mode.
//   3. Assert: scan "try_passed=true" and "timed_passed=true" — 50 clean iterations each, no false cycle abort.

import std.sync.*
import stdx.unittest.concurrent.*

class TryShape {
    let m = Mutex()
    let wins = AtomicInt64(0)
}

main() {
    let r = scenario("trylock_green").mode(PCT).iterations(50)
        .withState { => TryShape() }
        .actor { s =>
            if (s.m.tryLock()) {
                s.wins.fetchAdd(1)
                s.m.unlock()
            }
            0
        }
        .actor { s =>
            if (s.m.tryLock()) {
                s.wins.fetchAdd(1)
                s.m.unlock()
            }
            0
        }
        .verify { s => s.wins.load() >= 0 }
        .build().run()
    println("try_passed=${r.passed}")

    let t = scenario("timed_acquire_green").mode(PCT).consistencyModel(NoValidation).iterations(50)
        .withState { => Monitor() }
        .actor { s =>
            s.lock()
            let ok = s.wait(timeout: Duration.millisecond * 1)
            s.unlock()
            ok
        }
        .actor { s =>
            s.lock()
            s.notify()
            s.unlock()
            true
        }
        .build().run()
    println("timed_passed=${t.passed}")
}
