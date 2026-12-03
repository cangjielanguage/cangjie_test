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
// ASSERT: scan LMSPEC-G-19-PASS p1=1 p2=2

// TC-LMSPEC-G-19: Class instance properties declare modal types and overload by mode
// Intent: Class instance properties are declared with modal types, and same-name same-data-type properties of different modes resolve by receiver mode like member functions. A regression that rejects the modal property or mis-resolves the pair turns this case red.
// Steps:
//   1. Declare: modal class property declaration with same-name mode overloading; the body reads the property from both receivers.
//   2. Trigger: C19 { prop p: Int64 @ local? { get() { 1 } }; prop p: Int64 @ local! { get() { 2 } } }; c1: C19 @ local? = C19() reads p (expect 1); c2: C19 @ local! = C19() @ local! reads p (expect 2).
//   3. Assert: the run prints LMSPEC-G-19-PASS p1=1 p2=2.

class C19 {
    init() { }
    init(this @ local!) { exclave { } }
    prop p: Int64 @ local? { get() { 1 } }
    prop p: Int64 @ local! { get() { 2 } }
}

main(): Int64 {
    let c1: C19 @ local? = C19()
    let c2: C19 @ local! = C19() @ local!
    println("LMSPEC-G-19-PASS p1=${c1.p} p2=${c2.p}")
    0
}
