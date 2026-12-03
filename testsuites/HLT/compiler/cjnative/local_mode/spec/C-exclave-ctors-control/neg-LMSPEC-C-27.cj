/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f  2>&1 | compare %f
// ASSERT: scan exclave must be used in function

// neg-LMSPEC-C-27: An exclave body in a function with a Copyable local! return type is rejected
// Intent: Pin that the first qualification leg requires a return type that does not implement Copyable — Int64 @local! fails the leg and with no qualifying parameter the exclave body is rejected; acceptance turns this case red.
// Steps:
//   1. Declare: hInt(): Int64 @local! whose body is exclave { 7 }.
//   2. Trigger: hInt() — the qualification check fires at compile time.
//   3. Assert: compile must fail, scan "exclave must be used in function".

func hInt(): Int64 @local! {
    exclave {
        7
    }
}

main(): Int64 {
    let x: Int64 @local! = hInt()
    println("x=${x}")
    0
}
