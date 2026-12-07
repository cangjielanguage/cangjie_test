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

// gc-issue-1339-member-var-modal-annotation: a mode annotation on an instance member variable type is rejected
// An instance member variable mode follows the instance, so the type annotation on the member
// declaration must not carry a mode; let v: Int64 @ ~local = 0 inside class C is rejected. Failure
// signal: if the member declaration position stops checking for mode annotations again, the class
// compiles and this case turns red.
// Steps:
//   1. Declare: class C with the single member let v: Int64 @ ~local = 0.
//   2. Trigger: compile the file.
//   3. Assert: compilation fails with "unexpected modal type here" (compile stage); mapped to the EXEC-PIPE-1 scan line.
class C {
    let v: Int64 @ ~local = 0
}

main(): Int64 {
    return 0
}
