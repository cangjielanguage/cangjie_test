/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f  2>&1 | compare %f
// ASSERT: scan expected declaration

// neg-LMSPEC-C-04: A literal top-level exclave block is rejected
// Intent: Pin that an exclave expression may only appear inside a function body — a file-level exclave has no associated function and is rejected at the grammar level; acceptance turns this case red.
// Steps:
//   1. Declare: a legal main followed by a top-level exclave { println } block.
//   2. Trigger: the file itself, compiled.
//   3. Assert: compile must fail, scan "expected declaration".

main(): Int64 {
    println("main-runs")
    0
}

exclave {
    println("toplevel-exclave")
}
