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
// ASSERT: scan LMSPEC-B-15-PASS

// TC-LMSPEC-B-15: An external local! parameter returned from inside if/else branches
// Intent: Pin that returning an external local! parameter from conditional branches keeps the return legal — the external category follows the declaration site and does not degrade with control flow; rejection turns the case red.
// Steps:
//   1. Declare: P with a local! ctor, f2(a: P @ local!, flag: Bool): P @ local! returning a from both branches; assertion by the returned field value.
//   2. Trigger: q = f2(p, true) with p: P @ local!.
//   3. Assert: scan LMSPEC-B-15-PASS — q.v==0.

class P {
    var v: Int64 = 0
    init(this @ local!) { exclave { } }
}

func f2(a: P @ local!, flag: Bool): P @ local! {
    if (flag) { return a } else { return a }
}

main(): Int64 {
    let p: P @ local! = P()
    let q: P @ local! = f2(p, true)
    println("LMSPEC-B-15-PASS ${q.v}")
    0
}
