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

// neg-LMSPEC-C-26: An exclave body in a function failing both qualification legs is rejected
// Intent: Pin that a Unit-returning function (Copyable, non-modal return) with no local! non-Copyable parameter fails both qualification legs, so its exclave body is rejected; acceptance turns this case red.
// Steps:
//   1. Declare: hUnit(): Unit whose body is exclave { println }.
//   2. Trigger: hUnit() — the qualification check fires at compile time.
//   3. Assert: compile must fail, scan "exclave must be used in function".

func hUnit(): Unit {
    exclave {
        println("h-unit")
    }
}

main(): Int64 {
    hUnit()
    0
}
