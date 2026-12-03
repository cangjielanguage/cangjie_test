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
// ASSERT: scan PASS-E-33

// TC-LMSPEC-E-33: A cross-family Float64 to Int64 conversion keeps the @local? operand mode
// Intent: T(e) follows the operand's mode across numeric families: a Float64 @local? operand converts with Int64(d) and the result computes. A regression that rejects the conversion or corrupts the value turns this case red.
// Steps:
//   1. Declare: cross-family conversion over a modal operand; the body converts and compares.
//   2. Trigger: d: Float64 @local? = 5.0; x = Int64(d).
//   3. Assert: the run prints PASS-E-33 exactly when x == 5.

main(): Int64 {
    let d: Float64 @ local? = 5.0
    let x = Int64(d)
    if (x == 5) {
        println("PASS-E-33")
    } else {
        println("BAD-E-33")
    }
    return 0
}
