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
// ASSERT: scan LMSPEC-B-07-PASS

// TC-LMSPEC-B-07: A literal inside a tuple takes the context mode, so local! element plus literal yields a local! tuple
// Intent: Pin that ("A"-style pairing of a local! value with a bare literal) infers the tuple as local! — the literal adopts the needed mode — letting the whole tuple bind to a local! slot and its element read as local!; rejection turns the case red.
// Steps:
//   1. Declare: x: String @ local!; assertion by binding the inferred tuple and element to annotated slots.
//   2. Trigger: a1 = (x, "Hello") binding to (String, String) @ local! with e1: String @ local! = a1[0].
//   3. Assert: scan LMSPEC-B-07-PASS — both reads print expected values.

main(): Int64 {
    let x: String @ local! = "A"
    let a1 = (x, "Hello")
    let q1: (String, String) @ local! = a1
    let e1: String @ local! = a1[0]
    println("LMSPEC-B-07-PASS ${q1[0]}${e1}")
    0
}
