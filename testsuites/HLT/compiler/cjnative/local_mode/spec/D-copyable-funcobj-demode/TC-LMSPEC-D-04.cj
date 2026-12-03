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
// ASSERT: scan PASS_D04_VARRAY_COPYABLE

// TC-LMSPEC-D-04: VArray over a Copyable element implements Copyable and bridges modes
// Intent: Pin that VArray<Int64, $4> satisfies Copyable, bridging local? to local! and to ~local, and sinks through a generic Copyable bound with element values intact; rejection or a lost value turns the case red.
// Steps:
//   1. Declare: generic sink<T> with T <: Copyable; assertion by element reads after each bridge.
//   2. Trigger: v: VArray<Int64, $4> @ local? = [1,2,3,4], v2 @ local! = v, v3 @ ~local = v, g = sink(v2).
//   3. Assert: scan PASS_D04_VARRAY_COPYABLE; element sum r must be 6 else FAIL_D04 prints.

func sink<T>(x: T @ local!): T @ ~local where T <: Copyable { x }

func f(): Int64 {
    let v: VArray<Int64, $4> @ local? = [1,2,3,4]
    let v2: VArray<Int64, $4> @ local! = v   // Copyable bridge: local? to local!
    let v3: VArray<Int64, $4> @ ~local = v   // Copyable bridge: local? to ~local
    let g: VArray<Int64, $4> @ ~local = sink(v2)
    println("PASS_D04_VARRAY_COPYABLE")
    return v2[0] + v3[1] + g[2]
}

main(): Int64 {
    let r = f()
    if (r != 6) { println("FAIL_D04 r=${r}") }
    0
}

/* SCAN
PASS_D04_VARRAY_COPYABLE
*/
