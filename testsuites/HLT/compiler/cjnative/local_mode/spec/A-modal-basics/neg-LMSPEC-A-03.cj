/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f -o %output  2>&1 | compare %f
// ASSERT: scan unexpected modal type here

// neg-LMSPEC-A-03: A modal type on a class member variable declaration is rejected
// Intent: Pin that a member variable declaration takes a data type only — modes are deep, the member's mode follows the instance — so let x: String @ local! in a class body fails to compile; acceptance turns this case red.
// Note: rejection fires at parse stage (parse_unexpected_modal_type).
// Steps:
//   1. Declare: class C with member let x: String @ local! = "s".
//   2. Trigger: the class declaration itself, compiled.
//   3. Assert: compile must fail, scan "unexpected modal type here" — the member declaration position rejects a modal type.

class C {
    let x: String @ local! = "s"
}
main(): Int64 { 0 }
