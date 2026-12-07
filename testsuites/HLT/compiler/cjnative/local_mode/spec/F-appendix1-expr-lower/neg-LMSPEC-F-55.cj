/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f -o %output  2>&1 | compare %f
// ASSERT: scan expected 'Class-Tokens @local!', found 'Class-Tokens'

// neg-LMSPEC-F-55: A quote result is rejected at a Tokens @local! slot
// Intent: quote(...) is always Tokens @~local, and @~local is not a submode of @local!, so binding it to a Tokens @local! slot must be rejected. A regression that accepts the quote binding turns this case red.
// Steps:
//   1. Declare: quote ~local typing against an @local! slot.
//   2. Trigger: import std.ast.*; let t: Tokens @local! = quote(x + 1).
//   3. Assert: compile-time rejection anchored on `expected 'Class-Tokens @local!', found 'Class-Tokens'` (compile stage).

import std.ast.*
main(): Int64 {
    let t: Tokens @local! = quote(x + 1)
    println("NOPE")
    0
}

