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
// ASSERT: scan identical=true
// ASSERT: regex stats=schedules=[0-9]+ races=[0-9]+ parsimonious=[0-9]+ pushes=[0-9]+ pruned=[0-9]+ diverged=[0-9]+ salvaged=[0-9]+ dupSkipped=[0-9]+ maxStack=[0-9]+ sleepSkipped=[0-9]+ sleepBlocked=[0-9]+ rescues=[0-9]+

// TC-UTC-042: the DPOR exploration is identical across runs
// Intent: Pin that two consecutive DPOR explorations of the same scenario in one process produce byte-identical exploration statistics lines — no seed, no randomness; the stats differing means the determinism contract broke.
// Spec: PCT doc DPOR determinism contract (no seed, byte-level identity)
// Steps:
//   1. Declare: the lost-update counter SUT run twice in one main; the two stats strings are compared for equality and both are printed.
//   2. Trigger: two consecutive DPOR runs with a 100-schedule budget.
//   3. Assert: scan "identical=true" (stats1 == stats2); regex the stats field list "stats=schedules=<n> races=<n> parsimonious=<n> pushes=<n> pruned=<n> diverged=<n> salvaged=<n> dupSkipped=<n> maxStack=<n> sleepSkipped=<n> sleepBlocked=<n> rescues=<n>" — the full field list pinned.

import std.sync.*
import stdx.unittest.concurrent.*

class Counter {
    let value = AtomicInt64(0)

    func increment(): Int64 {
        let seen = value.load()
        value.store(seen + 1)
        return seen + 1
    }
}

main() {
    let first = scenario("lu_dpor_twice").mode(DPOR).iterations(100)
        .withState { => Counter() }
        .actor { c => c.increment() }
        .actor { c => c.increment() }
        .verify { c => c.value.load() == 2 }
        .build().run()
    let d1 = first.dporReport.getOrThrow()
    let s1 = d1.stats
    println("stats1=${s1}")

    let second = scenario("lu_dpor_twice").mode(DPOR).iterations(100)
        .withState { => Counter() }
        .actor { c => c.increment() }
        .actor { c => c.increment() }
        .verify { c => c.value.load() == 2 }
        .build().run()
    let d2 = second.dporReport.getOrThrow()
    let s2 = d2.stats
    println("stats=${s2}")
    println("identical=${s1 == s2}")
}
