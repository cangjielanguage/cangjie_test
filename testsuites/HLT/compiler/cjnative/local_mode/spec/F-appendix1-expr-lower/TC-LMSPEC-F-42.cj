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
// ASSERT: scan PASS-F-43 51
// ASSERT: scan-not FAIL

// TC-LMSPEC-F-43: The ~> composition operator composes mode-specified function objects
// Intent: f ~> g desugars to the composition lambda { x => g(f(x)) }, and its rules follow the desugared form — the case pins that a nested function carrying the explicit function mode specifier composes with a plain nested function and applies with the tag-first order: comp(5) = inc(tag(5)) = 51, while the reversed order would yield 60. A compiler that rejects the mode-specified operand composition or misorders the application turns this case red.
// Steps:
//   1. Declare: nested functions tag and inc, with tag carrying the explicit @ ~local function mode specifier.
//   2. Trigger: let comp = tag ~> inc; comp(5) — the composition applies tag first, then inc.
//   3. Assert: RUN prints PASS-F-43 51.

main(): Int64 {
    @ local? func tag(x: Int64): Int64 {
        x * 10
    }
    func inc(x: Int64): Int64 {
        x + 1
    }
    let comp = tag ~> inc
    println("PASS-F-43 ${comp(5)}")
    0
}
