/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 1
// EXEC-PIPE-1: %compiler %cmp_opt %f 2>&1 | compare %f
// ASSERT: scan trailing lambda cannot be used for non function nor option of function type
// ASSERT: scan-not non-function type

// TC-TLO-117: Any param, new-message double anchor
// Intent: Pin that a non-function type the lambda is assignable to (Any) is rejected at the legality-check stage with the message "trailing lambda cannot be used for non function nor option of function type"; the old message "non-function type" must not appear — its resurrection fails the case.
// Steps:
//   1. Declare: a(fn: Any).
//   2. Trigger: trailing a { i: Int64 => i } — the lambda itself is assignable to Any, so the rejection comes from the legality check, not the type check.
//   3. Assert: scan "trailing lambda cannot be used for non function nor option of function type"; scan-not "non-function type".

func a(fn: Any): Int64 { 0 }
main() {
    let r = a { i: Int64 => i }
    println(r)
}
