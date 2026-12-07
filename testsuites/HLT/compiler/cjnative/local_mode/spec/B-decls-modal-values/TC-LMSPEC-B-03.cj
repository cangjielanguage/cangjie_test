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
// ASSERT: scan LMSPEC-B-03-PASS

// TC-LMSPEC-B-03: Primitive literals take any mode from context, defaulting to ~local
// Intent: Pin that numeric, float, string, and boolean literals bind under ~local, local?, and local! annotations alike, and that a literal whose mode cannot be inferred defaults to ~local and stays assignable to a ~local slot; rejection of any binding turns the case red.
// Steps:
//   1. Declare: main-local literal bindings with explicit modal annotations plus one unlabeled binding; assertion by interpolating every value.
//   2. Trigger: Int32 @ ~local = 3, Float64 @ local? = 5.0, String @ local! = "Hello", Bool @ local? = true, Int64 @ local! = 42, unlabeled w = "Goodbye" then t: String @ ~local = w.
//   3. Assert: scan LMSPEC-B-03-PASS — all six values printed and t accepts the default-mode literal.

main(): Int64 {
    let x: Int32 @ ~local = 3
    let y: Float64 @ local? = 5.0
    let z: String @ local! = "Hello"
    let b: Bool @ local? = true
    let u: Int64 @ local! = 42
    let w = "Goodbye"
    let t: String @ ~local = w
    println("LMSPEC-B-03-PASS ${x} ${y} ${z} ${b} ${u} ${t}")
    0
}
