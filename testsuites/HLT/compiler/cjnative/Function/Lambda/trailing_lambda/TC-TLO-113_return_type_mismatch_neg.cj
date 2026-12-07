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

// TC-TLO-113: Lambda return type mismatch negative
// Intent: Pin that the lambda return type is checked too — a return type mismatching the stripped F's return reports mismatched types. Accepted = return type unchecked, failing the case.
// Steps:
//   1. Declare: m3(fn: ?(Int64)->Int64).
//   2. Trigger: m3({ x => "s" }) — returns String.
//   3. Assert: scan "mismatched types".

func m3(fn: ?(Int64)->Int64): Int64 {
    if (let Some(g) <- fn) { g(1) } else { -1 }
}
main() {
    let r = m3({ x => "s" })
    println(r)
}
