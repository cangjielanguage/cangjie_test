/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC: %compiler %import-cangjie-stdx %cmp_opt %f -o %output --experimental --cj-pct
// RUN-EXEC: %run_stdx %run_opt %output %run_args

// TC-UTC-001c: --experimental --cj-pct compiles and runs a package consumer
// Intent: Pin that the full flag pair compiles a source importing the concurrent package and the binary exits zero; a compile failure or nonzero exit means the flag pair broke the package link path.
// Spec: intro doc section 2 (imports and linking)
// Steps:
//   1. Declare: the case imports stdx.unittest.concurrent and std.sync; the exit codes are the assertion mechanism (a pure link-and-exit contract).
//   2. Trigger: compile with --experimental --cj-pct plus the two-package import and link flags, then run the binary.
//   3. Assert: compile exits 0 and the run exits 0 — no output anchors needed.

import std.sync.*
import stdx.unittest.concurrent.*

main() {
    println("flag_combo_ok")
}
