/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 2
// EXEC-PIPE-1: %compiler %cmp_opt %f 2>&1 | compare %f
// ASSERT: scan extra argument given for parameter list

// TC-TLO-126: Same-param paren-vs-trailing either-or negative
// Intent: Pin one-arg-per-param — the same param fed by a paren argument AND a trailing lambda reports extra argument. Accepted = dual arguments merged, failing the case. (A single argument with missing layers is a different behavior — filling, not duplication.)
// Steps:
//   1. Declare: f(fn: ?(Int64)->Int64) single param.
//   2. Trigger: f(Some({ i => i })) { j => j } — paren arg and trailing coexist.
//   3. Assert: scan "extra argument given for parameter list".

func f(fn: ?(Int64)->Int64) {}
main() {
    f(Some({ i => i })) { j => j }
}
