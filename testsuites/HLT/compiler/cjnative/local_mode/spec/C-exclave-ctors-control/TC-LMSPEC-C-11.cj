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
// ASSERT: scan PASS-C11-A
// ASSERT: scan PASS-C11-B
// ASSERT: scan PASS-C11-C
// ASSERT: scan-not FAIL

// TC-LMSPEC-C-11: Explicit-mode constructor calls C(args) @ m pick the matching constructor
// Intent: Pin that C() @ ~local assigns into a local? slot by submode, C(...) @ local! selects the local! constructor, and C(...) @ local? selects the local? constructor, each with field values intact; any explicit-mode call rejected turns the case red.
// Steps:
//   1. Declare: K2 with ~local, local!, and local? ctors; assertion by field reads.
//   2. Trigger: a: K2 @local? = K2(1) @ ~local; b: K2 @local! = K2(2) @ local!; c: K2 @local? = K2(3) @ local?.
//   3. Assert: scan PASS-C11-A, PASS-C11-B, PASS-C11-C; scan-not FAIL — v fields 1, 2, 3.

class K2 {
    var v: Int64
    init(this @ ~local, t: Int64) { this.v = t }
    init(this @ local!, t: Int64) { exclave { this.v = t } }
    init(this @ local?, t: Int64) { exclave { this.v = t } }
}

main(): Int64 {
    let a: K2 @local? = K2(1) @ ~local
    if (a.v == 1) {
        println("PASS-C11-A")
    } else {
        println("FAIL-C11-A a.v=${a.v}")
        return 1
    }
    let b: K2 @local! = K2(2) @ local!
    if (b.v == 2) {
        println("PASS-C11-B")
    } else {
        println("FAIL-C11-B b.v=${b.v}")
        return 1
    }
    let c: K2 @local? = K2(3) @ local?
    if (c.v == 3) {
        println("PASS-C11-C")
        return 0
    }
    println("FAIL-C11-C c.v=${c.v}")
    return 1
}
