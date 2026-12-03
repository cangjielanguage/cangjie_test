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
// ASSERT: scan PASS-C19-A
// ASSERT: scan-not FAIL

// TC-LMSPEC-C-19: Returning an external local! parameter directly is legal
// Intent: Pin that the return whitelist admits an external local! parameter — its lifetime binds the caller's region, so returning it is safe; rejection turns the case red.
// Steps:
//   1. Declare: fLeg2(p: R @local!): R @local! { return p }; assertion by identity of the result.
//   2. Trigger: fLeg2(c) with c: R @local! = R(9) @ local!.
//   3. Assert: scan PASS-C19-A; scan-not FAIL — d.v==9.

class R {
    var v: Int64
    init(this @ ~local, t: Int64) { this.v = t }
    init(this @ local!, t: Int64) { exclave { this.v = t } }
}

func fLeg2(p: R @local!): R @local! {
    return p
}

main(): Int64 {
    let c: R @local! = R(9) @ local!
    let d: R @local! = fLeg2(c)
    if (d.v == 9) {
        println("PASS-C19-A")
        return 0
    }
    println("FAIL-C19-A v=${d.v}")
    return 1
}
