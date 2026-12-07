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
// ASSERT: scan PASS_D02_IMPLICIT_COPYABLE

// TC-LMSPEC-D-02: Numeric, Rune, Bool, and Unit implicitly implement Copyable
// Intent: Pin that Int64, Float64, Rune, Bool, and Unit all satisfy a generic T <: Copyable bound and their local! values bridge down through such a generic sink; any type failing the bound turns the case red.
// Steps:
//   1. Declare: generic sink<T>(x: T @ local!): T @ ~local where T <: Copyable; assertion by reading the returned values.
//   2. Trigger: sink(i) with Int64 @local!, sink(2.5), sink(r) with Rune @local!, sink(b) with Bool @local!, sink(()).
//   3. Assert: scan PASS_D02_IMPLICIT_COPYABLE; scan "1 a true".

func sink<T>(x: T @ local!): T @ ~local where T <: Copyable { x }

func f(): Int64 {
    let i: Int64 @ local! = 1
    let i2: Int64 @ ~local = sink(i)
    let _ = sink(2.5)          // Float64
    let r: Rune @ local! = r'a'
    let r2: Rune @ ~local = sink(r)
    let b: Bool @ local! = true
    let b2: Bool @ ~local = sink(b)
    let _ = sink(())           // Unit
    println("PASS_D02_IMPLICIT_COPYABLE ${i2} ${r2} ${b2}")
    return i2
}

main(): Int64 {
    f()
    0
}

/* SCAN
PASS_D02_IMPLICIT_COPYABLE 1 a true
*/
