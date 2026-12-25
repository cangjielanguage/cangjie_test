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
// ASSERT: scan wildcard_passed=true

// TC-UTC-002a: wildcard std.sync import is rewritten to the mirror
// Intent: Pin that a wildcard std.sync import compiles under --cj-pct and the scenario using its atomic types passes; the rewrite failing means the import remap missed the wildcard form.
// Spec: PCT doc section 4.4 item 2 (every dotted path rooted at std.sync)
// Steps:
//   1. Declare: a scenario over an AtomicInt64 state with two balanced actors and a verify; the printed verdict is the assertion mechanism.
//   2. Trigger: import std.sync.*, compile under --cj-pct, run a 10-iteration scenario.
//   3. Assert: scan "wildcard_passed=true" — the rewritten types must behave identically to std.sync.

import std.sync.*
import stdx.unittest.concurrent.*

class C {
    let a = AtomicInt64(0)
}

main() {
    let r = scenario("wildcard_form").withState { => C() }
        .actor { c => c.a.fetchAdd(1) }
        .actor { c => c.a.fetchAdd(-1) }
        .verify { c => c.a.load() == 0 }
        .iterations(10).build().run()
    println("wildcard_passed=${r.passed}")
}
