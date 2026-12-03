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
// ASSERT: scan LMSPEC-G-18-PASS v=9

// TC-LMSPEC-G-18: A local? class constructor delegates super() as the first exclave expression
// Intent: A this @local? class constructor's body must start with a mandatory exclave, and super() as the first exclave expression delegates the same-mode (@local?) base constructor; the derived assignments after super() take effect. A regression that rejects the same-mode super delegation turns this case red.
// Steps:
//   1. Declare: super() delegation inside a local? constructor's mandatory exclave; the body reads the assigned field.
//   2. Trigger: B18 { init(this @ local?) { exclave { } } }; D18 <: B18 { var v: Int64 = 0; init(this @ local?) { exclave { super(); v = 9 } } }; d: D18 @ local? = D18().
//   3. Assert: the run prints LMSPEC-G-18-PASS v=9.

open class B18 {
    init(this @ local?) { exclave { } }
}

class D18 <: B18 {
    var v: Int64 = 0
    init(this @ local?) {
        exclave {
            super()
            v = 9
        }
    }
}

main(): Int64 {
    let d: D18 @ local? = D18()
    println("LMSPEC-G-18-PASS v=${d.v}")
    0
}
