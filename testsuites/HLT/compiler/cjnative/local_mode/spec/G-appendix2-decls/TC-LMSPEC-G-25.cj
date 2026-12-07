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
// ASSERT: scan LMSPEC-G-25-PASS ok

// TC-LMSPEC-G-25: The enum instance mode supermode rule with @local! arguments
// Intent: With a String @local! argument the instance mode m must be a supermode of @local!: both E25 @local! and E25 @local? are legal. A regression that rejects either supermode leg turns this case red.
// Steps:
//   1. Declare: the enum-instance supermode rule over @local! arguments; the body constructs both modes.
//   2. Trigger: s: String @ local! = "hello"; E25 { A(String) | B }; e1: E25 @ local! = E25.A(s); e2: E25 @ local? = E25.A(s).
//   3. Assert: the run prints LMSPEC-G-25-PASS ok.

enum E25 {
    A(String) | B
}

main(): Int64 {
    let s: String @ local! = "hello"
    let e1: E25 @ local! = E25.A(s)
    let e2: E25 @ local? = E25.A(s)
    println("LMSPEC-G-25-PASS ok")
    0
}
