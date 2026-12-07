/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f -o %output  2>&1 | compare %f
// ASSERT: scan cannot use exclave expression in main

// neg-LMSPEC-G-31: An exclave in main is rejected
// Intent: The body of main cannot be associated with any exclave expression, so exclave { ... } directly inside main must be rejected. A regression that accepts the main-body exclave turns this case red.
// Steps:
//   1. Declare: the exclave ban over main's body.
//   2. Trigger: main(): Int64 { exclave { println("x") }; 0 }.
//   3. Assert: compile-time rejection anchored on `cannot use exclave expression in main` (compile stage).

main(): Int64 {
    exclave {
        println("x")
    }
    0
}
