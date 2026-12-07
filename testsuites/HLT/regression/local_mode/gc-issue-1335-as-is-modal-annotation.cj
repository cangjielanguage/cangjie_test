/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */


// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f 2>&1 | compare %f
// ASSERT: scan unexpected modal type here

// gc-issue-1335-as-is-modal-annotation: a modal type annotation in as/is target position is rejected
// The as/is target type must be a plain data type; the modal annotations in s as String @local! and
// s is String @local? are outside the grammar and must be rejected. Failure signal: if the as/is
// target position stops checking for modal types again, the casts compile with the annotation
// silently stripped and this case turns red.
// Steps:
//   1. Declare: main casting s = "abc" as String @local! and testing s is String @local?.
//   2. Trigger: compile the file; the compiler reports the first illegal annotation.
//   3. Assert: compilation fails with "unexpected modal type here" (compile stage); mapped to the EXEC-PIPE-1 scan line.
main(): Int64 {
    let s = "abc"
    let o = s as String @local!
    let b = s is String @local?
    println("o=${o}")
    println("b=${b}")
    0
}
