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
// ASSERT: scan [DPOR] PCT iteration aborted after a detected wait-for deadlock.
// ASSERT: scan dl_passed=false schedules=3 exhausted=false deadlocked=true
// ASSERT: scan DEADLOCKED(cycle=0->1->0)

// TC-UTC-060: a proven wait-for cycle aborts with the cycle path and the binary survives
// Intent: Pin that two actors taking two locks in opposite orders through actorWithOps get their deadlock proven by the wait-for graph: the iteration aborts with the DPOR abort line, the exploration reports deadlocked=true and stops, and the recorded schedule carries the DEADLOCKED marker with the cycle path through both actors; a hang (no abort) or a missing cycle path means the cycle detector regressed. The binary must exit cleanly after the verdict.
// Spec: PCT doc deadlock detection contract (proven cycle aborts, conservative wait-for graph)
// Steps:
//   1. Declare: two actors, each a four-operation lock/unlock sequence over the same two mutexes in opposite orders via actorWithOps — the per-lock operations give the scheduler its decision points; the abort line, the verdict line, and the schedule marker are the assertion surfaces.
//   2. Trigger: run 100 schedules in DPOR mode and print the recorded schedule on failure.
//   3. Assert: scan "[DPOR] PCT iteration aborted after a detected wait-for deadlock."; scan "dl_passed=false schedules=3 exhausted=false deadlocked=true"; scan "DEADLOCKED(cycle=0->1->0)" — the cycle path covers actor 0 and actor 1.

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
    let d = result.dporReport.getOrThrow()
    println("dl_passed=${result.passed} schedules=${d.schedulesExplored} exhausted=${d.exhausted} deadlocked=${d.deadlocked}")
    let s = result.pctSchedule.getOrThrow()
    println("SCHED=${s.report()}")
}
