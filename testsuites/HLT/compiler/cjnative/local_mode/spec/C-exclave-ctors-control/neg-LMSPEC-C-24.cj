/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f  2>&1 | compare %f
// ASSERT: scan cannot return this expression of @local? mode outside exclave

// neg-LMSPEC-C-24: A local? local variable (not a parameter) returned directly is rejected
// Intent: Pin that the local? leg of the return whitelist requires the expression to be a parameter or a parameter's nested field — a let-declared local? local returned directly fails to compile; acceptance turns this case red.
// Steps:
//   1. Declare: fNegQ(): R @local? holding x: R @local? = R(2) declared in the body.
//   2. Trigger: return x from fNegQ.
//   3. Assert: compile must fail, scan "cannot return this expression of @local? mode outside exclave".

class R {
    var v: Int64
    init(this @ ~local, t: Int64) { this.v = t }
}

func fNegQ(): R @local? {
    let x: R @local? = R(2)
    return x
}

main(): Int64 { 0 }
