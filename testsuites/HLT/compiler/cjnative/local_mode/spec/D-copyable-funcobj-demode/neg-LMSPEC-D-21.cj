/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f -o %output  2>&1 | compare %f
// ASSERT: scan unexpected modifier 'demode'

// neg-LMSPEC-D-21: The demode modifier on a function-body local variable is rejected
// Intent: Pin that demode is a modifier for instance member variable declarations only — a local variable with demode fails to compile; acceptance turns this case red.
// Steps:
//   1. Declare: f(): Int64 holding demode let x = 5.
//   2. Trigger: the local declaration itself, compiled.
//   3. Assert: compile must fail, scan "unexpected modifier 'demode'".

func f(): Int64 {
    demode let x = 5   // demode is only for instance member variable declarations
    return x
}

main(): Int64 {
    println(f())
    0
}
