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
// ASSERT: scan PASS-C18-A
// ASSERT: scan-not FAIL

// TC-LMSPEC-C-18: Returning a ~local expression from a local? return type is legal
// Intent: Pin that the return whitelist admits an expression of ~local mode into a T @local? return slot, since ~local is a submode of local?; rejection of this return turns the case red.
// Steps:
//   1. Declare: fLeg1(): R @local? holding r: R @~local = R(1); assertion by the returned field value.
//   2. Trigger: fLeg1() from main.
//   3. Assert: scan PASS-C18-A; scan-not FAIL — a.v==1.

class R {
    var v: Int64
    init(this @ ~local, t: Int64) { this.v = t }
}

func fLeg1(): R @local? {
    let r: R @~local = R(1)
    return r
}

main(): Int64 {
    let a: R @local? = fLeg1()
    if (a.v == 1) {
        println("PASS-C18-A")
        return 0
    }
    println("FAIL-C18-A v=${a.v}")
    return 1
}
