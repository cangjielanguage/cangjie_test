/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 1
// EXEC-PIPE-1: %compiler %cmp_opt %f 2>&1 | compare %f
// ASSERT: scan mismatched types

// TC-TLO-112: Lambda input type mismatch negative
// Intent: Pin that a lambda whose explicit input type mismatches the stripped F reports mismatched types at the argument check. Accepted = the inference face is unchecked, failing the case.
// Steps:
//   1. Declare: m2(fn: ?(Int64)->Int64).
//   2. Trigger: m2({ x: String => 1 }) — explicit String input.
//   3. Assert: scan "mismatched types".

func m2(fn: ?(Int64)->Int64): Int64 {
    if (let Some(g) <- fn) { g(1) } else { -1 }
}
main() {
    let r = m2({ x: String => 1 })
    println(r)
}
