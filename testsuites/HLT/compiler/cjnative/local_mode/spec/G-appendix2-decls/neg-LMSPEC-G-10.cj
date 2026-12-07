/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f -o %output  2>&1 | compare %f
// ASSERT: scan overloaded instance property must be of the same data type

// neg-LMSPEC-G-10: Same-name struct properties with different data types are rejected
// Intent: Properties may overload only with identical data types and different modes; declaring p: Int64 @ local? and p: String @ local? must be rejected. A regression that accepts differing data types turns this case red.
// Steps:
//   1. Declare: the same-data-type rule for overloaded instance properties.
//   2. Trigger: struct S { prop p: Int64 @ local? { get() { 1 } }; prop p: String @ local? { get() { "" } } }; main body empty.
//   3. Assert: compile-time rejection anchored on `overloaded instance property must be of the same data type` (compile stage).

struct S {
    prop p: Int64 @ local? { get() { 1 } }
    prop p: String @ local? { get() { "" } }
}
main(): Int64 { 0 }
