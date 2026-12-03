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
// ASSERT: scan PASS-F-29

// TC-LMSPEC-F-29: Relational operators admit modal operands; member ==/!= reachable with default this
// Intent: == and comparisons resolve through operator declarations with Copyable integer operands of any mode admitted, and a non-Copyable class's member operator func ==/!= with default this is reachable from ~local receivers. A regression in either surface turns this case red.
// Steps:
//   1. Declare: relational operator admission over modal operands and member equality reachability; the body computes three results.
//   2. Trigger: a: Int64 @local! = 1, b: Int64 @local? = 1, a == b (expect true); NC(1) == NC(2) via member operator func == (expect false); NC(1) != NC(2) (expect true).
//   3. Assert: the run prints PASS-F-29 with true false true.

class NC {
    let v: Int64
    init(this @ ~local, v: Int64) { this.v = v }
    operator func ==(o: NC): Bool { return v == o.v }
    operator func !=(o: NC): Bool { return v != o.v }
}
main(): Int64 {
    let a: Int64 @local! = 1
    let b: Int64 @local? = 1
    let x = NC(1)
    let y = NC(2)
    println("PASS-F-29 ${a == b} ${x == y} ${x != y}")
    0
}

