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
// ASSERT: scan PASS-G29-A v=7
// ASSERT: scan-not FAIL

// neg-LMSPEC-G-29: An @local! enum instance is constructed from a literal argument taken at @local!
// Intent: The constructed enum instance's mode can be any mode m as long as m is a supermode of the argument modes, and a primitive literal argument may freely carry any mode — so the argument 7 is taken at local! and let e: E @ local! = E.A(7) compiles. A compiler that rejects the local! enum construction turns this case red.
// Steps:
//   1. Declare: enum E { A(Int64) | B } and the local! construction with a literal argument.
//   2. Trigger: let e: E @ local! = E.A(7); destructure e to read the associated value.
//   3. Assert: RUN prints PASS-G29-A v=7.

enum E {
    A(Int64) | B
}
main(): Int64 {
    let e: E @ local! = E.A(7)
    match (e) {
        case A(n) => println("PASS-G29-A v=${n}")
        case B => println("FAIL-G29-A")
    }
    0
}
