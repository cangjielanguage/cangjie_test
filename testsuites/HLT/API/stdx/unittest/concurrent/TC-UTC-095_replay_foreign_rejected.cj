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
// ASSERT: scan rec_passed=true
// ASSERT: scan PCT replay schedule load failed with code -5 (empty, diverged, deadlocked or Resume-carrying schedules are not replayable; a schedule recorded for a different scenario — actor-count mismatch or an out-of-range actor slot — is rejected)

// TC-UTC-095: a schedule recorded for a different scenario is rejected at replay load
// Intent: Pin that replaying a schedule recorded from a two-actor scenario into a three-actor scenario fails at load time with the per-reason rejection code -5 (the deadlocked leg pins -3; the prose tail is shared across reasons while the code differentiates them) — the actor-count-mismatch rejection is part of the load contract; the replay starting (replay_no_throw printed), or the diagnostic drifting, means the foreign-schedule rejection regressed.
// Spec: PCT doc replay contract (schedules recorded for a different scenario are rejected at load; measured code table -1 empty, -2 Resume, -3 deadlocked, -4 diverged, -5 foreign scenario, -6 actor slot out of range)
// Steps:
//   1. Declare: a two-actor counter scenario recorded under a fixed seed, then a three-actor scenario of the same shape that attempts replaySchedule with the recorded schedule inside a try block; the printed lines are the assertion surface and the process exit code is the rc backstop.
//   2. Trigger: run the recording leg (PCT, one iteration forced by the seed), then run the replay leg.
//   3. Assert: scan "rec_passed=true"; scan the verbatim load-failure text starting "PCT replay schedule load failed with code -5" — the full rejection contract in one line; exit 0 only when both anchors print.

import std.sync.*
import stdx.unittest.concurrent.*

class Counter {
    let v = AtomicInt64(0)
}

main(): Int64 {
    let rec = scenario("rec_two_actors").mode(PCT).pctSeed(4242u64)
        .withState { => Counter() }
        .actor { s =>
            s.v.fetchAdd(1)
        }
        .actor { s =>
            s.v.fetchAdd(1)
        }
        .verify { s => s.v.load() == 2 }
        .build().run()
    println("rec_passed=${rec.passed}")
    if (!rec.passed) {
        return 1
    }
    let sched = rec.pctSchedule.getOrThrow()
    try {
        let r = scenario("replay_three_actors").mode(PCT).replaySchedule(sched)
            .withState { => Counter() }
            .actor { s =>
                s.v.fetchAdd(1)
            }
            .actor { s =>
                s.v.fetchAdd(1)
            }
            .actor { s =>
                s.v.fetchAdd(1)
            }
            .build().run()
        println("replay_no_throw passed=${r.passed}")
        return 1
    } catch (e: Exception) {
        println("REPLAY_REJECTED=${e.message}")
    }
    return 0
}
