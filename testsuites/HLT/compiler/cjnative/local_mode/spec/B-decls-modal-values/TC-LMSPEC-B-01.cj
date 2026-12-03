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
// ASSERT: scan LMSPEC-B-01-PASS

// TC-LMSPEC-B-01: Non-member variable declarations in all three modes with a local! value entering a local? slot
// Intent: Pin that function-body declarations may use Array @ local!, String @ local!, Int64 @ local?, and String @ ~local, and that a local! array element flows into a local? slot by submode polymorphism; rejection of any binding turns the case red.
// Steps:
//   1. Declare: main-local bindings of the four modal types; assertion by interpolating every value into the printed marker.
//   2. Trigger: a: Array<Int64> @ local! = [1,2,3], s0: String @ local!, y: Int64 @ local? = 5, z: String @ ~local, w: Int64 @ local? = a[0].
//   3. Assert: scan LMSPEC-B-01-PASS — the marker line carries a[1]=="2", s0, y, z, w values.

main(): Int64 {
    let a: Array<Int64> @ local! = [1, 2, 3]
    let s0: String @ local! = "Hello"
    let y: Int64 @ local? = 5
    let z: String @ ~local = "z"
    let w: Int64 @ local? = a[0]
    println("LMSPEC-B-01-PASS ${a[1]} ${s0} ${y} ${z} ${w}")
    0
}
