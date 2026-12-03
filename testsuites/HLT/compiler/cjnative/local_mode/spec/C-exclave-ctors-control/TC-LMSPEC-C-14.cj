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
// ASSERT: scan PASS-C14-A
// ASSERT: scan-not FAIL

// TC-LMSPEC-C-14: A ~local constructor gains exclave association through a non-Copyable local! parameter
// Intent: Pin that a constructor qualifies for an exclave body not only by a local!/local? this mode but also by carrying at least one non-Copyable local! parameter — init(this @ ~local, p: K2 @local!) { exclave { ... } } compiles and runs; rejection turns the case red.
// Steps:
//   1. Declare: K7 with init(this @ ~local, p: K2 @local!) writing this.tag inside exclave; assertion by field read-back.
//   2. Trigger: K7(p) with p: K2 @local! built via the local! ctor.
//   3. Assert: scan PASS-C14-A; scan-not FAIL — tag==1.

class K2 {
    var v: Int64
    init(this @ ~local, t: Int64) { this.v = t }
    init(this @ local!, t: Int64) { exclave { this.v = t } }
}

class K7 {
    var tag: Int64
    init(this @ ~local) { this.tag = 0 }
    init(this @ ~local, p: K2 @local!) {
        exclave {
            this.tag = 1
        }
    }
}

main(): Int64 {
    let p: K2 @local! = K2(5) @ local!
    let k: K7 @~local = K7(p)
    if (k.tag == 1) {
        println("PASS-C14-A")
        return 0
    }
    println("FAIL-C14-A tag=${k.tag}")
    return 1
}
