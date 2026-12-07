/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 2
// EXEC-PIPE-1: %compiler %cmp_opt %f 2>&1 | compare %f
// ASSERT: scan mismatched types

// TC-TLO-123: Plain F param × explicit Some/None negative
// Intent: Pin no cross-type conversion — Option and function types do not convert; a plain F param receiving explicit Some/None reports mismatched types (wrapping happens only on bare-lambda arguments). Accepted = an implicit unwrap conversion was introduced, failing the case.
// Steps:
//   1. Declare: s(fn: (Int64)->Int64).
//   2. Trigger: s(Some({ i: Int64 => i })) and s(None) in one file.
//   3. Assert: scan "mismatched types".

func s(fn: (Int64)->Int64): Int64 { fn(1) }
main() {
    let r1 = s(Some({ i: Int64 => i }))
    let r2 = s(None)
    println("${r1} ${r2}")
}
