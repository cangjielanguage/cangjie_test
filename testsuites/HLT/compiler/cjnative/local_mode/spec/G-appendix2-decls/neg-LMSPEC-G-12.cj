/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f -o %output  2>&1 | compare %f
// ASSERT: scan expected data type here, got modal type

// neg-LMSPEC-G-12: A struct static var declared with a modal type is rejected
// Intent: The variable type of a static member variable declaration can only have mode ~local, so static var v: String @ local! must be rejected. A regression that accepts the modal static type turns this case red.
// Steps:
//   1. Declare: the ~local-only rule at the static member variable type position.
//   2. Trigger: struct S { static var v: String @ local! = "x" }; main body empty.
//   3. Assert: compile-time rejection anchored on `expected data type here, got modal type` (compile stage).

struct S {
    static var v: String @ local! = "x"
}
main(): Int64 { 0 }
