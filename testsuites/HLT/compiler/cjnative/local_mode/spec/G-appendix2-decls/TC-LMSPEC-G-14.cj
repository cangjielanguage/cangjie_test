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
// ASSERT: scan LMSPEC-G-14-PASS ORDER:member-init1-super-body-D-body

// TC-LMSPEC-G-14: Class member initializers run exactly before the super constructor call
// Intent: A class member's initialization expression evaluates and assigns exactly before the super constructor call, in the same region as that call. A regression that reorders member initialization against the super call turns this case red.
// Steps:
//   1. Declare: member-initializer evaluation order against super(); the body records evaluation into a global log.
//   2. Trigger: D14 <: B14 with var x: Int64 = mk14(1) (mk14 appends "member-init1-"), init() { super(); log += "D-body" }; B14's init appends "super-body-"; constructing D14() must produce member-init1-super-body-D-body.
//   3. Assert: the run prints LMSPEC-G-14-PASS ORDER:member-init1-super-body-D-body.

var glog14: String = ""

func mk14(tag: Int64): Int64 {
    glog14 = glog14 + "member-init${tag}-"
    tag
}

open class B14 {
    init() {
        glog14 = glog14 + "super-body-"
    }
}

class D14 <: B14 {
    var x: Int64 = mk14(1)
    init() {
        super()
        glog14 = glog14 + "D-body"
    }
}

main(): Int64 {
    let d = D14()
    println("LMSPEC-G-14-PASS ORDER:${glog14}")
    0
}
