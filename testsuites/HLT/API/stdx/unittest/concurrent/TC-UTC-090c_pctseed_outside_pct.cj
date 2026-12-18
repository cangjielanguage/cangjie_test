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
// ASSERT: scan rejected in DPOR mode (a fixed seed forces exactly one iteration — in DPOR that would cap the whole exploration budget; use mode(PCT))
// ASSERT: scan rejected in Stress mode (a fixed seed forces exactly one iteration — in DPOR that would cap the whole exploration budget; use mode(PCT))

// TC-UTC-090c: pctSeed outside PCT mode is rejected at build time
// Intent: Pin that pctSeed on a DPOR-mode and on a Stress-mode builder both throw IllegalArgumentException at build with the mode-naming rejection message; the message drifting (or either mode accepting the seed) means the exploration-budget guard regressed.
// Spec: PCT doc pctSeed contract (PCT-only, build-time rejection)
// Steps:
//   1. Declare: two try blocks — one builder with mode(DPOR).pctSeed(42), one with mode(Stress).pctSeed(42) — each completed to build(); both caught messages are printed.
//   2. Trigger: run the program.
//   3. Assert: scan the rejection tail "(a fixed seed forces exactly one iteration — in DPOR that would cap the whole exploration budget; use mode(PCT))" preceded by "rejected in DPOR mode" and by "rejected in Stress mode" — both modes named.

import std.sync.*
import stdx.unittest.concurrent.*

class C {
    let a = AtomicInt64(0)
}

main() {
    try {
        let b = scenario("seed_dpor").mode(DPOR).pctSeed(42)
            .withState { => C() }
            .actor { c => c.a.fetchAdd(1) }
            .build()
        println("NO_THROW")
    } catch (e: IllegalArgumentException) {
        println("IAE=${e.message}")
    }
    try {
        let b = scenario("seed_stress").mode(Stress).pctSeed(42)
            .withState { => C() }
            .actor { c => c.a.fetchAdd(1) }
            .build()
        println("NO_THROW")
    } catch (e: IllegalArgumentException) {
        println("IAE=${e.message}")
    }
}
