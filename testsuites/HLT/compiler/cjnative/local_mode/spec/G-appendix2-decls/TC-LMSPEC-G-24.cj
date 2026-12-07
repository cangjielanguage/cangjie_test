/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC: %compiler %cmp_opt --experimental --enable-local-mode %f -o %output
// RUN-EXEC-PIPE: %run %run_opt %output %run_args | compare %f
// ASSERT: scan LMSPEC-G-24-PASS ok

// TC-LMSPEC-G-24: The enum instance mode must be a supermode of the argument modes (~local arguments)
// Intent: The constructed enum instance's mode m must be a supermode of all argument modes: with a ~local Copyable Int64 argument both E24 @~local and E24 @local? are legal. A regression that rejects either supermode leg turns this case red.
// Steps:
//   1. Declare: the enum-instance supermode rule over ~local arguments; the body constructs both modes.
//   2. Trigger: E24 { A(Int64) | B }; e1: E24 @ ~local = E24.A(7); e2: E24 @ local? = E24.A(7).
//   3. Assert: the run prints LMSPEC-G-24-PASS ok.

enum E24 {
    A(Int64) | B
}

main(): Int64 {
    let e1: E24 @ ~local = E24.A(7)
    let e2: E24 @ local? = E24.A(7)
    println("LMSPEC-G-24-PASS ok")
    0
}
