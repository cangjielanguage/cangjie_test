/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %import-cangjie-stdx %cmp_opt %f -o %output --experimental --cj-pct 2>&1 | compare %f
// ASSERT: scan can not find package 'stdx.unittest.sync.deep'
// EXEC-1: %compiler %import-cangjie-stdx %cmp_opt %f --experimental

// TC-UTC-002d: deep subpackage import path is rewritten (mirror name in the diagnostic)
// Intent: Pin that a deep dotted import rooted at std.sync is rewritten under --cj-pct: the compile fails because neither side has the subpackage, and the diagnostic names stdx.unittest.sync (the rewrite target) rather than std.sync; the control compile without --cj-pct fails identically on rc, proving the flag is what flips the named package.
// Spec: PCT doc section 4.4 item 2 (deeper subpackage paths)
// Steps:
//   1. Declare: the file imports std.sync.deep.Type, a path that exists in neither package; the diagnostic package name is the rewrite evidence.
//   2. Trigger: compile under --cj-pct (fails naming the mirror), then compile the same file with --experimental alone (fails on rc with the same shape).
//   3. Assert: scan "can not find package 'stdx.unittest.sync.deep'" on the flagged leg; the unflagged control leg asserts exit code 1 only — its std.sync.deep text is deliberately unanchored because each compare validates the shared anchor set.

import std.sync.deep.Type

main() {
    println("unreachable")
}
