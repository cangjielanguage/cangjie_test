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
// ASSERT: scan LMSPEC-G-12-PASS p1=1 p2=2

// TC-LMSPEC-G-12: Same-name same-type struct properties overload by mode
// Intent: Multiple instance properties with the same name and identical data type but different modes are legal and resolve by receiver mode like member functions: a @local? receiver reads 1, a @local! receiver reads 2. A regression that rejects the property pair or mis-resolves turns this case red.
// Steps:
//   1. Declare: same-name property overloading by mode; the body reads the property from both receivers.
//   2. Trigger: S12 { prop p: Int64 @ local? { get() { 1 } }; prop p: Int64 @ local! { get() { 2 } } }; s1: S12 @ local? = S12() reads p (expect 1); s2: S12 @ local! = S12() @ local! reads p (expect 2).
//   3. Assert: the run prints LMSPEC-G-12-PASS p1=1 p2=2.

struct S12 {
    init() { }
    init(this @ local!) { exclave { } }
    prop p: Int64 @ local? { get() { 1 } }
    prop p: Int64 @ local! { get() { 2 } }
}

main(): Int64 {
    let s1: S12 @ local? = S12()
    let s2: S12 @ local! = S12() @ local!
    println("LMSPEC-G-12-PASS p1=${s1.p} p2=${s2.p}")
    0
}
