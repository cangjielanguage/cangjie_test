/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f -o %output  2>&1 | compare %f
// ASSERT: scan expected declaration

// neg-LMSPEC-D-11: A member function with a @ local? descriptor is rejected
// Intent: Pin that instance member functions take no function mode descriptor (their mode is fixed), so @ local? func m() inside a class fails to compile; acceptance turns this case red.
// Steps:
//   1. Declare: class KC with @ local? func m(): Int64.
//   2. Trigger: the member declaration itself, compiled.
//   3. Assert: compile must fail, scan "expected declaration".

class KC {
    let id: Int64
    init(this @ ~local) { this.id = 1 }
    @ local? func m(): Int64 { this.id }   // a member function must not carry a function mode descriptor
}

main(): Int64 {
    println(KC().m())
    0
}
