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
// ASSERT: scan PASS-F-39

// TC-LMSPEC-F-39: Coalescing ?? over @local? operands yields an @local? value
// Intent: a ?? d desugars to a match whose Some binding follows the selector's mode; with ?L @local? and L @local? operands the result binds to an L @local? slot. A regression that mis-types the coalesced result turns this case red.
// Steps:
//   1. Declare: coalescing desugaring with binding-mode law; the body binds the result to an @local? slot.
//   2. Trigger: a: ?L @local? = L(1) @local!; d: L @local? = L(2) @local!; r: L @local? = a ?? d (Some arm, expect v=1).
//   3. Assert: the run prints PASS-F-39 with r.v=1.

class L {
    let v: Int64
    init(this @ local!, x: Int64) { exclave { v = x } }
}
main(): Int64 {
    let a: ?L @local? = L(1) @local!
    let d: L @local? = L(2) @local!
    let r: L @local? = a ?? d
    println("PASS-F-39 ${r.v}")
    0
}

