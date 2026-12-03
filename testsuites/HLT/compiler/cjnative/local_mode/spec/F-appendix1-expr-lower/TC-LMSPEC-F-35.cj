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
// ASSERT: scan PASS-F-35

// TC-LMSPEC-F-35: Range sugar iterates with a @local! start operand
// Intent: The range sugar s..3 desugars to a Range construction call and admits Copyable integer operands of any mode, so iterating s..3 with s @local! compiles and sums. A regression that rejects the modal sugar operand turns this case red.
// Steps:
//   1. Declare: range-sugar admission over a modal start operand; the body iterates and accumulates.
//   2. Trigger: s: Int64 @local! = 0; for (i in s..3) { n += i } (expect 0+1+2 = 3).
//   3. Assert: the run prints PASS-F-35 with n=3.

main(): Int64 {
    let s: Int64 @local! = 0
    var n: Int64 = 0
    for (i in s..3) { n += i }
    println("PASS-F-35 ${n}")
    0
}

