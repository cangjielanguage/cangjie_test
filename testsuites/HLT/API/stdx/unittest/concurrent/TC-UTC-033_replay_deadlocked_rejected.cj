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
// ASSERT: scan dl_passed=false
// ASSERT: scan PCT replay schedule load failed with code -3 (empty, diverged, deadlocked or Resume-carrying schedules are not replayable; a schedule recorded for a different scenario — actor-count mismatch or an out-of-range actor slot — is rejected)

// TC-UTC-033: a deadlocked schedule is rejected at replay load time
// Intent: Pin that replaying a schedule marked deadlocked fails at load time with the verbatim code -3 diagnostic — never partially applied; the diagnostic drifting or the replay starting means the load-time rejection regressed.
// Spec: PCT doc replay contract (deadlocked schedules not replayable)
// Steps:
//   1. Declare: the cross-lock actorWithOps SUT whose DPOR exploration provably deadlocks; the main catches the replay exception and prints its message; the printed lines are the assertion surface.
//   2. Trigger: run the DPOR exploration (deadlock aborts one schedule), then attempt replaySchedule with the recorded schedule.
//   3. Assert: scan "dl_passed=false"; scan the verbatim load-failure text starting "PCT replay schedule load failed with code -3" — the full rejection contract in one line.

import std.collection.ArrayList
import std.sync.*
import stdx.unittest.concurrent.*

class TwoLocks {
    let a = Mutex()
    let b = Mutex()
}

func opsLockFirst(): ArrayList<Operation<TwoLocks>> {
    let ops = ArrayList<Operation<TwoLocks>>()
    ops.add(operation<Int64, TwoLocks>("lockA") { st => st.a.lock(); 0 })
    ops.add(operation<Int64, TwoLocks>("lockB") { st => st.b.lock(); 0 })
    ops.add(operation<Int64, TwoLocks>("unlockB") { st => st.b.unlock(); 0 })
    ops.add(operation<Int64, TwoLocks>("unlockA") { st => st.a.unlock(); 0 })
    return ops
}

func opsLockSecond(): ArrayList<Operation<TwoLocks>> {
    let ops = ArrayList<Operation<TwoLocks>>()
    ops.add(operation<Int64, TwoLocks>("lockB") { st => st.b.lock(); 0 })
    ops.add(operation<Int64, TwoLocks>("lockA") { st => st.a.lock(); 0 })
    ops.add(operation<Int64, TwoLocks>("unlockA") { st => st.a.unlock(); 0 })
    ops.add(operation<Int64, TwoLocks>("unlockB") { st => st.b.unlock(); 0 })
    return ops
}

main() {
    let result = scenario("cross_locks_ops").mode(DPOR).iterations(100)
        .withState { => TwoLocks() }
        .actorWithOps(opsLockFirst().toArray())
        .actorWithOps(opsLockSecond().toArray())
        .build().run()
    println("dl_passed=${result.passed}")
    let s = result.pctSchedule.getOrThrow()
    try {
        let r = scenario("cross_locks_ops").mode(PCT).replaySchedule(s)
            .withState { => TwoLocks() }
            .actorWithOps(opsLockFirst().toArray())
            .actorWithOps(opsLockSecond().toArray())
            .build().run()
        println("replay_no_throw passed=${r.passed}")
    } catch (e: Exception) {
        println("REPLAY_REJECTED=${e.message}")
    }
}
