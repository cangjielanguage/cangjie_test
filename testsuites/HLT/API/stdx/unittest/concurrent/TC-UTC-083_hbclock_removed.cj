/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %import-cangjie-stdx %cmp_opt %f -o %output --experimental --cj-pct 2>&1 | compare %f
// ASSERT: scan undeclared identifier 'HBClock'

// TC-UTC-083: the stress-doc HBClock no longer exists
// Intent: Pin that HBClock, recorded in the stress-testing document's API surface, was removed from the package: a use site fails to compile with an unresolved-identifier diagnostic under --cj-pct; the name resolving again means the removed surface was reintroduced.
// Spec: stress doc HBClock record vs PCT doc section 4.14 (delta table — removed)
// Steps:
//   1. Declare: the file imports the concurrent package and calls HBClock.reset(); the compile diagnostic is the assertion surface.
//   2. Trigger: compile under --cj-pct.
//   3. Assert: scan "undeclared identifier 'HBClock'" — the removed API stays removed.

import stdx.unittest.concurrent.*

main() {
    HBClock.reset()
    println("clock")
}
