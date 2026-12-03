/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f -o %output  2>&1 | compare %f
// ASSERT: scan expected declaration, found '@'

// neg-LMSPEC-G-22: A class member function with a function mode specifier is rejected
// Intent: Class instance member functions do not take a function mode specifier; `@ local? func f()` inside a class must be rejected at parse stage. A regression that accepts the function-mode spelling turns this case red.
// Steps:
//   1. Declare: the no-function-mode rule for class member functions.
//   2. Trigger: class C { @ local? func f(): Int64 { 1 } }; main body empty.
//   3. Assert: parse-stage rejection anchored on `expected declaration, found '@'` (compile stage).

class C {
    @ local? func f(): Int64 { 1 }
}
main(): Int64 { 0 }
