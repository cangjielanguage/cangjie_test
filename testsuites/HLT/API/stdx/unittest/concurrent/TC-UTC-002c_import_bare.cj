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
// ASSERT: scan bare_passed=true

// TC-UTC-002c: bare std.sync import binds the mirror to the sync qualifier
// Intent: Pin that a bare package import (import std.sync) compiles under --cj-pct and qualified sync.AtomicInt64 usage inside the body resolves against the mirror and behaves correctly; an unresolved qualifier or a wrong verdict means the remap missed the bare form.
// Spec: PCT doc section 4.4 item 2 (the bare import std.sync)
// Steps:
//   1. Declare: the file imports std.sync bare and references sync.AtomicInt64 qualified in the state class; the printed verdict is the assertion mechanism.
//   2. Trigger: compile under --cj-pct and run a 10-iteration balanced scenario over the qualified state.
//   3. Assert: scan "bare_passed=true" — the bare-import rewrite must keep the sync qualifier bound to the mirror.

import std.sync
import stdx.unittest.concurrent.*

class C {
    let a = sync.AtomicInt64(0)
}

main() {
    let r = scenario("bare_form").withState { => C() }
        .actor { c => c.a.fetchAdd(1) }
        .actor { c => c.a.fetchAdd(-1) }
        .verify { c => c.a.load() == 0 }
        .iterations(10).build().run()
    println("bare_passed=${r.passed}")
}
