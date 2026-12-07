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
// ASSERT: scan PASS-E-32

// TC-LMSPEC-E-32: Numeric conversion keeps the @local? operand mode
// Intent: For T(e) the result mode equals the operand's mode: an Int64 @local? operand converts within the numeric family (Float64(x), Int64(x)) and the results bind to @local? slots. A regression that drops or changes the operand mode turns this case red.
// Steps:
//   1. Declare: numeric-conversion mode propagation; the body binds both conversion results to @local? slots.
//   2. Trigger: x: Int64 @local? = 42; d = Float64(x); q: Float64 @local? = d (expect 42.0); back: Int64 @local? = Int64(x) (expect 42).
//   3. Assert: the run prints PASS-E-32 exactly when q == 42.0 and back == 42.

main(): Int64 {
    let x: Int64 @ local? = 42
    let d = Float64(x)
    let q: Float64 @ local? = d
    let back: Int64 @ local? = Int64(x)
    if (q == 42.0 && back == 42) {
        println("PASS-E-32")
    } else {
        println("BAD-E-32")
    }
    return 0
}
