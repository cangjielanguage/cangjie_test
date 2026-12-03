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
// ASSERT: scan PASS-F-54

// TC-LMSPEC-F-54: A quote expression is Tokens @~local
// Intent: The quote(...) expression's type is Tokens @ ~local, so it binds to a Tokens @~local slot. A regression that mis-types the quote expression turns this case red.
// Steps:
//   1. Declare: quote-expression result typing.
//   2. Trigger: import std.ast.*; t: Tokens @~local = quote(x + 1).
//   3. Assert: the run prints PASS-F-54.

import std.ast.*
main(): Int64 {
    let t: Tokens @~local = quote(x + 1)
    println("PASS-F-54")
    0
}

