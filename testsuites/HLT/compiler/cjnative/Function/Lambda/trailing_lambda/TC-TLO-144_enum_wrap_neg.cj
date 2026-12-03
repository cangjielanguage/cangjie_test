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

// TC-TLO-144: User-enum wrapped fn negative
// Intent: Pin that the judgment accepts only Option — user enum E { V(F) } is outside the judgment domain, rejected without auto-wrap. Auto-wrapped and accepted fails the case.
// Steps:
//   1. Declare: enum E { | V((Int64)->Int64) }; test(a: E).
//   2. Trigger: trailing test { x: Int64 => x }.
//   3. Assert: scan "mismatched types" (argument-check stage).

enum E {
    | V((Int64) -> Int64)
}
func test(a: E): Unit {}
main() {
    test { x: Int64 => x }
}
