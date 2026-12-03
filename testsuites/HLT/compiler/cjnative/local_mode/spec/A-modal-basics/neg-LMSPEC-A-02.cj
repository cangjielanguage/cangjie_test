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

// neg-LMSPEC-A-02: A modal type as a generic type argument is rejected
// Intent: Pin that modal types do not appear as arguments of generic types, so Array<String @ ~local> fails to compile; acceptance turns this case red.
// Steps:
//   1. Declare: the generic instantiation Array<String @ ~local> @ ~local used as a variable type.
//   2. Trigger: let arr: Array<String @ ~local> @ ~local = Array<String>().
//   3. Assert: compile must fail, scan "unexpected modal type here" — the modal argument is rejected where a data type is required.

func f() {
    let arr: Array<String @ ~local> @ ~local = Array<String>()
    println(arr.size)
}
main(): Int64 { f(); 0 }
