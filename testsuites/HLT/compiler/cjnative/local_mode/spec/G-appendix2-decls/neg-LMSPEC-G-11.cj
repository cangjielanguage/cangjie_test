/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f -o %output  2>&1 | compare %f
// ASSERT: scan redefinition of declaration

// neg-LMSPEC-G-11: Same-name same-modal-type struct properties are rejected
// Intent: Declaring two properties with the same name and the same modal type is a redefinition and must be rejected. A regression that accepts the duplicate declaration turns this case red.
// Steps:
//   1. Declare: the redefinition rule for identical property declarations.
//   2. Trigger: struct S { prop p: Int64 @ local? { get() { 1 } }; prop p: Int64 @ local? { get() { 2 } } }; main body empty.
//   3. Assert: compile-time rejection anchored on `redefinition of declaration` (compile stage).

struct S {
    prop p: Int64 @ local? { get() { 1 } }
    prop p: Int64 @ local? { get() { 2 } }
}
main(): Int64 { 0 }
