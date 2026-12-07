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
// ASSERT: scan PASS-C04-A
// ASSERT: scan-not FAIL

// TC-LMSPEC-C-04: An exclave may reference an outer local! variable whose type is Copyable
// Intent: Pin that the exclave reference ban covers only local?/local! variables of non-Copyable type — an Int64 @local! outer local is readable inside the block (a value type cannot dangle when the region ends); rejecting the Copyable reference turns the case red.
// Steps:
//   1. Declare: copyableOuter(a: W @local!) holding n: Int64 @local! = 42, exclave body copying n into m and writing a.w; assertion by field read-back.
//   2. Trigger: copyableOuter on a local! W instance.
//   3. Assert: scan PASS-C04-A; scan-not FAIL — a.w==42.

class W {
    var w: Int64
    init(this @ ~local) { this.w = 0 }
    init(this @ local!) { exclave { this.w = 0 } }
}

func copyableOuter(a: W @local!): Unit {
    let n: Int64 @local! = 42
    exclave {
        let m: Int64 @local! = n
        a.w = m
    }
}

main(): Int64 {
    let a: W @local! = W() @ local!
    copyableOuter(a)
    if (a.w == 42) {
        println("PASS-C04-A")
        return 0
    }
    println("FAIL-C04-A a.w=${a.w}")
    return 1
}
