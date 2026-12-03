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
// ASSERT: scan PASS_D03_TUPLE_COPYABLE

// TC-LMSPEC-D-03: A tuple whose elements are all Copyable implements Copyable and bridges in every direction
// Intent: Pin that (Int64, Bool) bridges local! to ~local and back, that a mixed-mode tuple literal infers local? then downcasts to local!, and that the tuple sinks through a generic Copyable bound with values intact; rejection or a lost value turns the case red.
// Steps:
//   1. Declare: generic sink<T> as in the Copyable-bound form; assertion by element reads after each bridge.
//   2. Trigger: t: (Int64, Bool) @ local! to t2 @ ~local to t3 @ local!, m = (a, cb) inferring local?, m2: (Int64, Bool) @ local! = m, g = sink(m2).
//   3. Assert: scan PASS_D03_TUPLE_COPYABLE; element sum r must be 4 else FAIL_D03 prints.

func sink<T>(x: T @ local!): T @ ~local where T <: Copyable { x }

func f(): Int64 {
    let a: Int64 @ local! = 1
    let b: Bool @ local! = true
    let t: (Int64, Bool) @ local! = (a, b)
    let t2: (Int64, Bool) @ ~local = t    // tuple is Copyable: local! bridges to ~local
    let t3: (Int64, Bool) @ local! = t2   // reverse direction: ~local to local!
    let cb: Bool @ ~local = b
    let m: (Int64, Bool) @ local? = (a, cb)   // LUB(local!, ~local) = local?
    let m2: (Int64, Bool) @ local! = m    // local? downcasts to local!
    let g: (Int64, Bool) @ ~local = sink(m2)
    println("PASS_D03_TUPLE_COPYABLE")
    return t2[0] + t3[0] + m2[0] + g[0]
}

main(): Int64 {
    let r = f()
    if (r != 4) { println("FAIL_D03 r=${r}") }
    0
}

/* SCAN
PASS_D03_TUPLE_COPYABLE
*/
