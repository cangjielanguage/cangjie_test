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
// ASSERT: scan PASS-F-38

// TC-LMSPEC-F-38: Logical operators admit modal Bool operands and yield Bool @~local
// Intent: && and || are declared on Copyable Bool and admit operands of any mode; the result Bool @~local binds to a Bool @~local slot. A regression that rejects modal logical operands or mis-types the result turns this case red.
// Steps:
//   1. Declare: logical operator admission over modal operands and result typing; the body selects a leg at runtime and binds the result.
//   2. Trigger: f(b1: Bool @local!, b2: Bool @local?, flag: Bool) returns b1 && b2 for flag=true (t=true, u=false, expect false); r: Bool @~local = f(t, u, true).
//   3. Assert: the run prints PASS-F-38 with r=false.

func f(b1: Bool @local!, b2: Bool @local?, flag: Bool): Bool {
    if (flag) {
        return b1 && b2
    } else {
        return b1 || b2
    }
}
main(): Int64 {
    let t: Bool @local! = true
    let u: Bool @local? = false
    let r: Bool @~local = f(t, u, true)
    println("PASS-F-38 ${r}")
    0
}

