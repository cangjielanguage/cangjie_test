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

// TC-TLO-146: Option<non-function> param negative
// Intent: Pin that Option<Int64> strips to a non-function type — reported as mismatched types at the argument check. Passed = the stripped-to-non-function judgment missing, failing the case.
// Steps:
//   1. Declare: test(a: Option<Int64>).
//   2. Trigger: trailing test { x: Int64 => x }.
//   3. Assert: scan "mismatched types".

func test(a: Option<Int64>): Unit {}
main() {
    test { x: Int64 => x }
}
