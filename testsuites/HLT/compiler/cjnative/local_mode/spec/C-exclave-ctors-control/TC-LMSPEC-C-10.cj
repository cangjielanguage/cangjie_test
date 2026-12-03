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
// ASSERT: scan PASS-C10-A
// ASSERT: scan PASS-C10-B
// ASSERT: scan PASS-C10-C
// ASSERT: scan-not FAIL

// TC-LMSPEC-C-10: Constructor instance-mode qualification — ~local ctors build ~local and (via submode) local? instances, local! ctors build local! instances
// Intent: Pin that a class with only ~local ctors constructs @ ~local directly and @ local? through the ~local constructor plus submode assignment, and a class with a local! ctor constructs @ local!; any path rejected or wrong value turns the case red.
// Steps:
//   1. Declare: Q with only init(this @ ~local, t), K2 with ~local and local! ctors; assertion by field reads.
//   2. Trigger: x: Q @~local = Q(1); z: Q @local? = Q(2); y: K2 @local! = K2(3) @ local!.
//   3. Assert: scan PASS-C10-A, PASS-C10-B, PASS-C10-C; scan-not FAIL — v fields 1, 2, 3.

class Q {
    var v: Int64
    init(this @ ~local, t: Int64) { this.v = t }
}

class K2 {
    var v: Int64
    init(this @ ~local, t: Int64) { this.v = t }
    init(this @ local!, t: Int64) { exclave { this.v = t } }
}

main(): Int64 {
    let x: Q @~local = Q(1)
    if (x.v == 1) {
        println("PASS-C10-A")
    } else {
        println("FAIL-C10-A x.v=${x.v}")
        return 1
    }
    let z: Q @local? = Q(2)
    if (z.v == 2) {
        println("PASS-C10-B")
    } else {
        println("FAIL-C10-B z.v=${z.v}")
        return 1
    }
    let y: K2 @local! = K2(3) @ local!
    if (y.v == 3) {
        println("PASS-C10-C")
        return 0
    }
    println("FAIL-C10-C y.v=${y.v}")
    return 1
}
