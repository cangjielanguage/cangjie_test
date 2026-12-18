/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %import-cangjie-stdx %cmp_opt %f -o %output --experimental --cj-pct 2>&1 | compare %f
// ASSERT: scan is 'internal' which cannot be imported

// TC-UTC-003: hand-written import of the internal mirror is rejected
// Intent: Pin that stdx.unittest.sync stays internal: a hand-written import fails to compile with the internal-package diagnostic even under --cj-pct (only the compiler's own rewrite carries the exemption marker); the diagnostic disappearing means the accessibility gate regressed.
// Spec: PCT doc section 4.4 item 2 (hand-written import still rejected)
// Steps:
//   1. Declare: the file imports stdx.unittest.sync.* directly; the compile diagnostic is the assertion surface.
//   2. Trigger: compile under --cj-pct.
//   3. Assert: scan "is 'internal' which cannot be imported" — the internal-package gate fires on the hand-written import.

import stdx.unittest.sync.*

main() {
    let m = Monitor()
    println("${m != null}")
}
