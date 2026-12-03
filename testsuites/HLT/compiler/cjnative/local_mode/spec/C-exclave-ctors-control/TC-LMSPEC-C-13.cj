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
// ASSERT: scan PASS-C13-A
// ASSERT: scan PASS-C13-B
// ASSERT: scan-not FAIL

// TC-LMSPEC-C-13: A local? constructor's exclave body may initialize this fields, and a local? receiver reads them back
// Intent: Pin that init(this @ local?, p: Int64 @local!) { exclave { this.t = p } } compiles with the field-write exemption for the under-construction instance, the constructed local? instance exposes the field, and a this @ local? method reads it; rejection or a lost write turns the case red.
// Steps:
//   1. Declare: Kq with the local? ctor and tagOf(this @ local?) returning this.t == 3; assertion by direct field read and through the method.
//   2. Trigger: kq: Kq @local? = Kq(3) @ local!, then kq.t and kq.tagOf().
//   3. Assert: scan PASS-C13-A and PASS-C13-B; scan-not FAIL — t==3 and tag true.

class Kq {
    var t: Int64
    init(this @ ~local) { this.t = 0 }
    init(this @ local?, p: Int64 @local!) {
        exclave {
            this.t = p
        }
    }
    func tagOf(this @ local?): Bool @local? { this.t == 3 }
}

main(): Int64 {
    let kq: Kq @local? = Kq(3) @ local?
    if (kq.t == 3) {
        println("PASS-C13-A")
    } else {
        println("FAIL-C13-A t=${kq.t}")
        return 1
    }
    let tag: Bool @local? = kq.tagOf()
    if (tag == true) {
        println("PASS-C13-B")
        return 0
    }
    println("FAIL-C13-B tag=${tag == true}")
    return 1
}
