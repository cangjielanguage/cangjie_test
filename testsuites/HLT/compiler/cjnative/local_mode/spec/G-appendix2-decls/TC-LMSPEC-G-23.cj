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
// ASSERT: scan LMSPEC-G-23-PASS ok

// TC-LMSPEC-G-23: Parameterless enum construction takes any mode, defaulting to ~local
// Intent: A parameterless enum constructor produces an instance of arbitrary mode: an @local! annotation is honored (e1: E23 @ local!), and without annotation the instance defaults to ~local and enters a data-type (E23) parameter. A regression that restricts the parameterless instance mode or breaks the default turns this case red.
// Steps:
//   1. Declare: parameterless enum construction mode freedom and ~local default; the body binds both forms.
//   2. Trigger: e1: E23 @ local! = E23.A; e2 = E23.A; sink23(e2) with sink23(e: E23): Int64 (expect 1).
//   3. Assert: the run prints LMSPEC-G-23-PASS ok.

enum E23 {
    A | B(Int64)
}

func sink23(e: E23): Int64 { 1 }

main(): Int64 {
    let e1: E23 @ local! = E23.A
    let e2 = E23.A
    let r = sink23(e2)
    println("LMSPEC-G-23-PASS ok")
    0
}
