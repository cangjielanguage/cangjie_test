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
// ASSERT: scan wait stats (spans in decision events):
// ASSERT: regex actor 1: waits=[1-9][0-9]* blocks=[0-9]+ totalSpan=[0-9]+ maxSpan=[0-9]+ open=[0-9]+

// TC-UTC-034: waitStatsReport renders one accounting row per actor
// Intent: Pin that waitStatsReport prints the header line and exactly one "actor N: waits=... blocks=... totalSpan=... maxSpan=... open=..." row per actor, with the blocking actor carrying a positive waits count; the row shape drifting means the wait accounting report regressed.
// Spec: PCT doc wait statistics contract (spans in decision events)
// Steps:
//   1. Declare: two actors each locking the same mutex through actorWithOps so the DPOR exploration interleaves them and the second locker blocks on the held lock; the main prints waitStatsReport of the recorded schedule.
//   2. Trigger: run 50 schedules in DPOR mode; the last schedule's report carries the wait stats.
//   3. Assert: scan the header "wait stats (spans in decision events):"; regex the blocking actor's row "actor 1: waits=<positive> blocks=<n> totalSpan=<n> maxSpan=<n> open=<n>" — the row field list verbatim.

import std.collection.ArrayList
import std.sync.*
import stdx.unittest.concurrent.*

class Solo {
    let m = Mutex()
    let counter = AtomicInt64(0)
}

func lockUnlock(): ArrayList<Operation<Solo>> {
    let ops = ArrayList<Operation<Solo>>()
    ops.add(operation<Int64, Solo>("lock") { st => st.m.lock(); 0 })
    ops.add(operation<Int64, Solo>("add") { st => st.counter.fetchAdd(1) })
    ops.add(operation<Int64, Solo>("unlock") { st => st.m.unlock(); 0 })
    return ops
}

main() {
    let wt = scenario("wait_stats").mode(DPOR).iterations(50)
        .withState { => Solo() }
        .actorWithOps(lockUnlock().toArray())
        .actorWithOps(lockUnlock().toArray())
        .verify { h => h.counter.load() == 2 }
        .build().run()
    println("ws_passed=${wt.passed}")
    if (let Some(s) <- wt.pctSchedule) {
        println(s.waitStatsReport())
    }
}
