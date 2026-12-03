/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f -o %output  2>&1 | compare %f
// ASSERT: scan expected a argument name after ',' in parameter list

// neg-LMSPEC-G-03: A this specifier placed after a normal parameter is rejected
// Intent: The this mode specifier must be the first element of the parameter list; init(a: Int64, this @ local?) must be rejected at parse stage. A regression that accepts a misplaced this specifier turns this case red.
// Steps:
//   1. Declare: the first-position rule for the this mode specifier in parameter lists.
//   2. Trigger: struct S { init(a: Int64, this @ local?) { } }; main body empty.
//   3. Assert: parse-stage rejection anchored on `expected a argument name after ',' in parameter list` (compile stage).

struct S {
    init(a: Int64, this @ local?) { }
}
main(): Int64 { 0 }
