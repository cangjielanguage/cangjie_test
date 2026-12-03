/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 2
// EXEC-PIPE-1: %compiler %cmp_opt %f 2>&1 | compare %f
// ASSERT: scan missing argument for parameter list

// TC-TLO-122: Newline break negative
// Intent: Pin that a trailing lambda must be on the same line as the call — the { λ } on the line after f(1) is not a trailing argument; reported as a missing argument. The newline lambda accepted as trailing fails the case.
// Steps:
//   1. Declare: f(a: Int64, fn: F) with two params.
//   2. Trigger: let r = f(1), then { i => i * 2 } on the next line — two lines, two statements.
//   3. Assert: scan "missing argument for parameter list".

func f(a: Int64, fn: (Int64)->Int64): Int64 { fn(a) }
main() {
    let r = f(1)
    { i => i * 2 }
    println(r)
}
