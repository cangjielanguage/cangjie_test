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
// ASSERT: scan PASS-C08-A
// ASSERT: scan PASS-C08-B
// ASSERT: scan PASS-C08-C
// ASSERT: scan PASS-C08-D
// ASSERT: scan-not FAIL

// TC-LMSPEC-C-08: Overloads distinguished only by this mode resolve to the most specific this mode
// Intent: Pin that o(this @ ~local, s), o(this @ local?, s), and o(this @ local!) form legal overloads and resolution picks by receiver mode: ~local picks the ~local one, local? (with arg) picks the local? one, local! without args picks the no-arg one, and local! with args picks the local? one; any pick deviating turns the case red.
// Steps:
//   1. Declare: three o overloads each recording their identity into global sel; assertion by checking sel after every call.
//   2. Trigger: c0 @~local .o("x") then c1 @local? .o("y") then c2 @local! .o() then c2 .o("z").
//   3. Assert: scan PASS-C08-A, PASS-C08-B, PASS-C08-C, PASS-C08-D; scan-not FAIL — sel reads 0, 1, 2, 1 in order.

var sel: Int64 = -1

class C {
    init(this @ ~local) {}
    init(this @ local!) { exclave { println("c-bang") } }
    func o(this @ ~local, s: String): Unit { sel = 0 }
    func o(this @ local?, s: String): Unit { sel = 1 }
    func o(this @ local!): Unit { sel = 2 }
}

main(): Int64 {
    let c0: C @~local = C()
    c0.o("x")
    if (sel == 0) {
        println("PASS-C08-A")
    } else {
        println("FAIL-C08-A sel=${sel}")
        return 1
    }
    let c1: C @local? = c0
    c1.o("y")
    if (sel == 1) {
        println("PASS-C08-B")
    } else {
        println("FAIL-C08-B sel=${sel}")
        return 1
    }
    let c2: C @local! = C() @ local!
    c2.o()
    if (sel == 2) {
        println("PASS-C08-C")
    } else {
        println("FAIL-C08-C sel=${sel}")
        return 1
    }
    c2.o("z")
    if (sel == 1) {
        println("PASS-C08-D")
        return 0
    }
    println("FAIL-C08-D sel=${sel}")
    return 1
}
