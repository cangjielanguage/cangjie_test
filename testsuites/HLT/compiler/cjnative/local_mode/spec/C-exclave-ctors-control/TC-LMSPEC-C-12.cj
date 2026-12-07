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
// ASSERT: scan PASS-C12-A
// ASSERT: scan-not FAIL

// TC-LMSPEC-C-12: A local! constructor's canonical form — mandatory exclave as the first body expression
// Intent: Pin that init(this @ local!, p: String @local!) { exclave { this.f = p } } compiles and the constructed instance's field is readable; the canonical form rejected or the write lost turns the case red.
// Steps:
//   1. Declare: Kc with a ~local default ctor and the local! ctor assigning this.f inside exclave; assertion by field read-back.
//   2. Trigger: Kc("sb") @ local!.
//   3. Assert: scan PASS-C12-A; scan-not FAIL — f=="sb".

class Kc {
    var f: String
    init(this @ ~local) { this.f = "" }
    init(this @ local!, p: String @local!) {
        exclave {
            this.f = p
        }
    }
}

main(): Int64 {
    let k: Kc @local! = Kc("sb") @ local!
    if (k.f == "sb") {
        println("PASS-C12-A")
        return 0
    }
    println("FAIL-C12-A f=${k.f}")
    return 1
}
