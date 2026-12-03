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

// neg-LMSPEC-B-07: A modal annotation as an array element type is rejected
// Intent: Pin that Array's element argument position takes a data type only, so Array<Int64 @ local!> @ ~local fails to compile; acceptance turns this case red.
// Steps:
//   1. Declare: an array type with a modal annotation on its element argument.
//   2. Trigger: let a: Array<Int64 @ local!> @ ~local = [1, 2].
//   3. Assert: compile must fail, scan "unexpected modal type here".

func f() {
    let a: Array<Int64 @ local!> @ ~local = [1, 2]
    println(a.size)
}

main(): Int64 { f(); 0 }
