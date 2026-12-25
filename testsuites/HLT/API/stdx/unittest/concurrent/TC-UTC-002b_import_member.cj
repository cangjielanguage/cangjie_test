/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE: %compiler %import-cangjie-stdx %cmp_opt %f -o %output --experimental --cj-pct 2>&1 | compare %f
// ASSERT: scan unused import 'stdx.unittest.sync.Mutex'

// TC-UTC-002b: member std.sync import is rewritten to the mirror
// Intent: Pin that a member import (import std.sync.Mutex) resolves to the mirror package under --cj-pct: the compiler prints the unused-import warning with the REWRITTEN name, direct diagnostic evidence of the rewrite; the warning naming std.sync instead means the remap skipped member imports.
// Spec: PCT doc section 4.4 item 2 (member imports)
// Steps:
//   1. Declare: the file imports std.sync.AtomicInt64 (used by the body) and std.sync.Mutex (deliberately unused so the compiler names its resolved package in the unused-import warning); the warning text is the rewrite evidence and the compile exit code is the gate.
//   2. Trigger: compile under --cj-pct and pipe stderr into compare.
//   3. Assert: scan "unused import 'stdx.unittest.sync.Mutex'" — the diagnostic names the mirror, proving the rewrite. Runtime semantics of member-imported types are covered by the sibling cases.

import std.sync.AtomicInt64
import std.sync.Mutex
import stdx.unittest.concurrent.*

class C {
    let a = AtomicInt64(0)
}

main() {
    let r = scenario("member_form").withState { => C() }
        .actor { c => c.a.fetchAdd(1) }
        .actor { c => c.a.fetchAdd(-1) }
        .verify { c => c.a.load() == 0 }
        .iterations(10).build().run()
    println("member_passed=${r.passed}")
}
