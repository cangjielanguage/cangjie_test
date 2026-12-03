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

// neg-LMSPEC-A-05: A modal annotation inside a tuple element type is rejected
// Intent: Pin that a tuple element position is an ordinary type position where only a data type is allowed, so (String @ local?, Int64) fails to compile; acceptance turns this case red.
// Steps:
//   1. Declare: a tuple type whose first element carries a modal annotation, used as a variable type.
//   2. Trigger: let t: (String @ local?, Int64) = ("a", 1).
//   3. Assert: compile must fail, scan "unexpected modal type here".

func f() {
    let t: (String @ local?, Int64) = ("a", 1)
    println(t[1])
}
main(): Int64 { f(); 0 }
