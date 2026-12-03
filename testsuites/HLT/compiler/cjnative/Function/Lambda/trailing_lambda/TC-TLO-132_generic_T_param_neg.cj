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
// ASSERT: scan-not generic type without upper bound of function type
// ASSERT: scan-not non-function type

// TC-TLO-132: Generic T param + annotated trailing lambda negative
// Intent: Pin generic rejection with triple text anchors — generic params are always rejected with the message "trailing lambda cannot be used for non function nor option of function type"; the messages "generic type without upper bound of function type" and "non-function type" must not appear. Silent pass or either forbidden message present fails the case.
// Steps:
//   1. Declare: a<T>(fn: T).
//   2. Trigger: trailing a { i: Int64 => i }.
//   3. Assert: scan "trailing lambda cannot be used for non function nor option of function type"; scan-not "generic type without upper bound of function type"; scan-not "non-function type".

func a<T>(fn: T): Int64 { 0 }
main() {
    let r = a { i: Int64 => i }
    println(r)
}
