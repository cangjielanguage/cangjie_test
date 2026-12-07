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
// ASSERT: scan PASS-F-34

// TC-LMSPEC-F-34: Bitwise operators admit modal integer operands
// Intent: The bitwise operators are declared on Copyable integers and admit operands of any mode: << >> & | ^ over Int64 @local! and Int64 @local?. A regression that rejects modal bitwise operands turns this case red.
// Steps:
//   1. Declare: bitwise operator admission over modal Copyable operands; the body computes three expressions.
//   2. Trigger: f(a: Int64 @local!, b: Int64 @local?) returns (a << 2) & (b | 1) (expect 12 & 5 = 4 for 3, 5); a ^ 1 (expect 2); a >> 1 (expect 1).
//   3. Assert: the run prints PASS-F-34 with 4 2 1.

func f(a: Int64 @local!, b: Int64 @local?): Int64 {
    return (a << 2) & (b | 1)
}
main(): Int64 {
    let a: Int64 @local! = 3
    let b: Int64 @local? = 5
    println("PASS-F-34 ${f(a, b)} ${a ^ 1} ${a >> 1}")
    0
}

