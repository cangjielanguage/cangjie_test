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
// ASSERT: scan PASS-C20-A
// ASSERT: scan-not FAIL

// TC-LMSPEC-C-20: Returning a local? parameter directly is legal
// Intent: Pin that the return whitelist admits a local? parameter (or its nested field) into a local? return slot; rejection turns the case red.
// Steps:
//   1. Declare: fLeg3(p: R @local?): R @local? { return p }; assertion by the returned field value.
//   2. Trigger: fLeg3(e) with e: R @local? = R(4).
//   3. Assert: scan PASS-C20-A; scan-not FAIL — g.v==4.

class R {
    var v: Int64
    init(this @ ~local, t: Int64) { this.v = t }
}

func fLeg3(p: R @local?): R @local? {
    return p
}

main(): Int64 {
    let e: R @local? = R(4)
    let g: R @local? = fLeg3(e)
    if (g.v == 4) {
        println("PASS-C20-A")
        return 0
    }
    println("FAIL-C20-A v=${g.v}")
    return 1
}
