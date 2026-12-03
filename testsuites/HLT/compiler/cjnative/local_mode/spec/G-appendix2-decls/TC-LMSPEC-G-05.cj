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
// ASSERT: scan LMSPEC-G-05-PASS ORDER:member-exclavebody

// TC-LMSPEC-G-05: A local? constructor evaluates member initializers before the exclave body
// Intent: In a this @local? constructor, member initialization happens during the evaluation of the mandatory exclave, after the region closes and before the exclave body executes. A regression that reorders member initialization against the exclave body turns this case red.
// Steps:
//   1. Declare: member-initializer evaluation order in a local? constructor; the body records evaluation into a global log.
//   2. Trigger: S5 { var v: Int64 = mk5(); init(this @ local?) { exclave { log += "exclavebody" } } } where mk5 appends "member-"; constructing S5() must produce member-exclavebody.
//   3. Assert: the run prints LMSPEC-G-05-PASS ORDER:member-exclavebody.

var glog5: String = ""

func mk5(): Int64 {
    glog5 = glog5 + "member-"
    1
}

struct S5 {
    var v: Int64 = mk5()
    init(this @ local?) {
        exclave {
            glog5 = glog5 + "exclavebody"
        }
    }
}

main(): Int64 {
    let s: S5 @ local? = S5()
    println("LMSPEC-G-05-PASS ORDER:${glog5}")
    0
}
