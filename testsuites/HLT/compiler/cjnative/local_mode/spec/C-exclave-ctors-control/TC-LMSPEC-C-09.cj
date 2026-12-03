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
// ASSERT: scan PASS-C09-A
// ASSERT: scan-not FAIL

// TC-LMSPEC-C-09: Overriding with an identical this mode satisfies the interface obligation
// Intent: Pin that an implementation whose this mode specifier exactly matches the interface method's implements the interface, and a call through the interface reference dispatches to the implementation; the matching override rejected or the dispatch missing turns the case red.
// Steps:
//   1. Declare: interface I with f(s: String): Unit, class D implementing public func f(this @ ~local, s) writing a global hit flag; assertion by the flag after an interface-typed call.
//   2. Trigger: i.f("x") with i: I @~local = d.
//   3. Assert: scan PASS-C09-A; scan-not FAIL — hit==1.

interface I {
    func f(s: String): Unit
}

var hit: Int64 = 0

class D <: I {
    public func f(this @ ~local, s: String): Unit { hit = 1 }
}

main(): Int64 {
    let d: D @~local = D()
    let i: I @~local = d
    i.f("x")
    if (hit == 1) {
        println("PASS-C09-A")
        return 0
    }
    println("FAIL-C09-A hit=${hit}")
    return 1
}
