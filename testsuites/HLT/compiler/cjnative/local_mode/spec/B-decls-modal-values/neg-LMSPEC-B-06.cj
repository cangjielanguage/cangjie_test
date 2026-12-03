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

// neg-LMSPEC-B-06: A modal annotation inside a tuple element type is rejected
// Intent: Pin that tuple and array types are parameterized by data types, not modal types, so (Int64 @ local!, Int64) @ ~local fails to compile; acceptance turns this case red.
// Steps:
//   1. Declare: a tuple type with a modal annotation on its first element.
//   2. Trigger: let t: (Int64 @ local!, Int64) @ ~local = (1, 2).
//   3. Assert: compile must fail, scan "unexpected modal type here".

func f() {
    let t: (Int64 @ local!, Int64) @ ~local = (1, 2)
    println(t[0])
}

main(): Int64 { f(); 0 }
