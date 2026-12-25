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
// ASSERT: scan IAE=Iteration count must be at least 1.
// ASSERT: scan IAE=Priority change point budget must be >= 0.
// ASSERT: scan IAE=Starvation threshold must be >= 1.
// ASSERT: scan IAE=Switch bound must be >= 0 (or -1 for unbounded).

// TC-UTC-091: out-of-range knob values reject immediately
// Intent: Pin that iterations(0), priorityChangePoints(-1), starvationThreshold(0), and switchBound(-2) each throw IllegalArgumentException at the setter with their per-knob messages; any value passing or any message drifting means the knob range guards regressed.
// Spec: stress_testing.md knob defaults and bounds table
// Steps:
//   1. Declare: four try blocks, each chaining one invalid knob onto a builder; all four caught messages are printed.
//   2. Trigger: run the program.
//   3. Assert: scan all four verbatim messages — "Iteration count must be at least 1.", "Priority change point budget must be >= 0.", "Starvation threshold must be >= 1.", and "Switch bound must be >= 0 (or -1 for unbounded).".

import std.sync.*
import stdx.unittest.concurrent.*

class C {
    let a = AtomicInt64(0)
}

main() {
    try {
        scenario("zi").withState { => C() }.iterations(0).actor { c => c.a.fetchAdd(1) }
        println("NO_THROW")
    } catch (e: IllegalArgumentException) {
        println("IAE=${e.message}")
    }
    try {
        scenario("np").withState { => C() }.priorityChangePoints(-1).actor { c => c.a.fetchAdd(1) }
        println("NO_THROW")
    } catch (e: IllegalArgumentException) {
        println("IAE=${e.message}")
    }
    try {
        scenario("zt").withState { => C() }.starvationThreshold(0).actor { c => c.a.fetchAdd(1) }
        println("NO_THROW")
    } catch (e: IllegalArgumentException) {
        println("IAE=${e.message}")
    }
    try {
        scenario("bb").withState { => C() }.switchBound(-2).actor { c => c.a.fetchAdd(1) }
        println("NO_THROW")
    } catch (e: IllegalArgumentException) {
        println("IAE=${e.message}")
    }
}
