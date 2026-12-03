/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f  2>&1 | compare %f
// ASSERT: scan no matching function declaration for function call

// neg-LMSPEC-C-10: A local? receiver calling a default-mode method is rejected
// Intent: Pin that a method without a this specifier is equivalent to this @ ~local, and local? is not a submode of ~local, so the call fails to compile; acceptance turns this case red.
// Steps:
//   1. Declare: class FH with a no-specifier plain() and h: FH @local?.
//   2. Trigger: h.plain().
//   3. Assert: compile must fail, scan "no matching function declaration for function call".

class FH {
    init(this @ ~local) {}
    func plain(): Unit { println("plain") }
}

main(): Int64 {
    let h: FH @local? = FH()
    h.plain()
    0
}
