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
// ASSERT: scan PASS_D05_EXTEND_COPYABLE

// TC-LMSPEC-D-05: extend S2 <: Copyable {} grants the Copyable qualification retroactively
// Intent: Pin that a struct not marked Copyable at declaration gains the qualification through an extend declaration, after which modal bridging applies; the extend rejected or bridging broken turns the case red.
// Steps:
//   1. Declare: struct S2 with dual ctors, then extend S2 <: Copyable {}; assertion by reading x after each bridging copy.
//   2. Trigger: a: S2 @ local! = S2() @ local!, b: S2 @ ~local = a, c: S2 @ local! = b.
//   3. Assert: scan PASS_D05_EXTEND_COPYABLE; sum r must be 4 else FAIL_D05 prints.

struct S2 {
    var x: Int64
    init(this @ ~local) { this.x = 1 }
    init(this @ local!) { exclave { this.x = 2 } }
}

extend S2 <: Copyable {}   // extending Copyable after declaration is legal

func f(): Int64 {
    let a: S2 @ local! = S2() @ local!
    let b: S2 @ ~local = a
    let c: S2 @ local! = b
    println("PASS_D05_EXTEND_COPYABLE")
    return b.x + c.x
}

main(): Int64 {
    let r = f()
    if (r != 4) { println("FAIL_D05 r=${r}") }
    0
}

/* SCAN
PASS_D05_EXTEND_COPYABLE
*/
