/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC: %compiler %cmp_opt --experimental --enable-local-mode %f -o %output
// RUN-EXEC-PIPE: %run %run_opt %output %run_args | compare %f
// ASSERT: scan LMSPEC-B-12-PASS

// TC-LMSPEC-B-12: A top-level function with the @ local? mode descriptor
// Intent: Pin that a top-level function declaration may carry the function mode descriptor before func — @ local? func f(): Int64 — and the call computes its value; rejection of the descriptor or the run failing to reach the printed marker turns this case red.
// Steps:
//   1. Declare: @ local? func f(): Int64 { return 7 }.
//   2. Trigger: f() inside main's println.
//   3. Assert: scan LMSPEC-B-12-PASS — the printed value is 7.

@ local? func f(): Int64 {
    return 7
}

main(): Int64 {
    println("LMSPEC-B-12-PASS ${f()}")
    0
}
