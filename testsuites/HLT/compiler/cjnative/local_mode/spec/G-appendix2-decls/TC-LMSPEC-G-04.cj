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
// ASSERT: scan LMSPEC-G-04-PASS ORDER:e1-e2-body

// TC-LMSPEC-G-04: A ~local constructor evaluates member initializers in declaration order before the body
// Intent: In a this @~local constructor, member initialization expressions evaluate in declaration order and complete before the constructor body runs. A regression that reorders the initializers or runs them after the body turns this case red.
// Steps:
//   1. Declare: member-initializer evaluation order in a ~local constructor; the body records evaluation into a global log.
//   2. Trigger: S4 { var a: Int64 = mk4(1); var b: Int64 = mk4(2); init() { log += "body" } } where mk4 appends "e<tag>-"; constructing S4() must produce e1-e2-body.
//   3. Assert: the run prints LMSPEC-G-04-PASS ORDER:e1-e2-body.

var glog: String = ""

func mk4(tag: Int64): Int64 {
    glog = glog + "e${tag}-"
    tag
}

struct S4 {
    var a: Int64 = mk4(1)
    var b: Int64 = mk4(2)
    init() {
        glog = glog + "body"
    }
}

main(): Int64 {
    let s = S4()
    println("LMSPEC-G-04-PASS ORDER:${glog}")
    0
}
