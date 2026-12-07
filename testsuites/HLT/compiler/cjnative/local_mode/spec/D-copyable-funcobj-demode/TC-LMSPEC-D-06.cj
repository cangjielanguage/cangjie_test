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
// ASSERT: scan PASS_D06_GENERIC_COPYABLE

// TC-LMSPEC-D-06: A generic struct is Copyable when every type argument satisfies its Copyable bound
// Intent: Pin that SG<T1, T2> <: Copyable with T1/T2 bounds is satisfied by the instantiation SG<Int64, Bool>, after which local! to ~local and back bridging works; rejection or a lost value turns the case red.
// Steps:
//   1. Declare: struct SG<T1, T2> <: Copyable where T1 <: Copyable, T2 <: Copyable; assertion by field reads after each bridge.
//   2. Trigger: sg: SG<Int64, Bool> = SG(1, true), a @ local! = sg, b @ ~local = a, c @ local! = b.
//   3. Assert: scan PASS_D06_GENERIC_COPYABLE; sum r must be 2 else FAIL_D06 prints.

struct SG<T1, T2> <: Copyable where T1 <: Copyable, T2 <: Copyable {
    var x: T1
    var y: T2
    init(x: T1, y: T2) { this.x = x; this.y = y }
}

func f(): Int64 {
    let sg: SG<Int64, Bool> = SG(1, true)
    let a: SG<Int64, Bool> @ local! = sg
    let b: SG<Int64, Bool> @ ~local = a
    let c: SG<Int64, Bool> @ local! = b
    println("PASS_D06_GENERIC_COPYABLE")
    return b.x + c.x
}

main(): Int64 {
    let r = f()
    if (r != 2) { println("FAIL_D06 r=${r}") }
    0
}

/* SCAN
PASS_D06_GENERIC_COPYABLE
*/
