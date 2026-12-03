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
// ASSERT: scan PASS-F-24

// TC-LMSPEC-F-24: ++/-- accept arbitrary-mode integer operands and yield Unit @~local
// Intent: The increment and decrement operators work on Copyable integers of any mode: @local! and @local? operands both update, and the whole expression is Unit @~local so it binds to a Unit @~local slot. A regression that restricts operand modes or mis-types the result turns this case red.
// Steps:
//   1. Declare: ++/-- operand mode freedom and Unit @~local result typing; the body applies both operators and binds the expression result.
//   2. Trigger: a: Int64 @local! = 5, a++; b: Int64 @local? = 5, b--; u: Unit @~local = (a++).
//   3. Assert: the run prints PASS-F-24 with a=7 and b=4.

main(): Int64 {
    var a: Int64 @local! = 5
    a++
    var b: Int64 @local? = 5
    b--
    let u: Unit @~local = (a++)
    println("PASS-F-24 ${a} ${b}")
    0
}

