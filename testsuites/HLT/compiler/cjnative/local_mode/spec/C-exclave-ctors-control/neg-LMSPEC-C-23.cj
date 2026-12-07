/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f  2>&1 | compare %f
// ASSERT: scan cannot return expression of internal @local! mode

// neg-LMSPEC-C-23: A function-born internal local! value returned directly is rejected
// Intent: Pin that an internal local! value — born in this function's body, not a parameter — is outside the return whitelist and its return fails to compile; acceptance turns this case red.
// Steps:
//   1. Declare: fNeg(): R @local! holding x: R @local! = R(1) @ local! built in the body.
//   2. Trigger: return x from fNeg.
//   3. Assert: compile must fail, scan "cannot return expression of internal @local! mode".

class R {
    var v: Int64
    init(this @ ~local, t: Int64) { this.v = t }
    init(this @ local!, t: Int64) { exclave { this.v = t } }
}

func fNeg(): R @local! {
    let x: R @local! = R(1) @ local!
    return x
}

main(): Int64 { 0 }
