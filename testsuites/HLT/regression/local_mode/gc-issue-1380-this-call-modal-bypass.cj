/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f 2>&1 | compare %f
// ASSERT: scan mismatched types

// gc-issue-1380-this-call-modal-bypass: this-qualified call keeps the modal return check
// Intent: Returning this.g() from f(): This, where g takes this @ local? and returns This @ local?, must be rejected exactly like the bare g() spelling: the @local? result of g must not flow into the unmodal This return slot. The this-qualified spelling compiling through turns this case red.
// Steps:
//   1. Declare: class C with func g(this @ local?): This @ local? and func f(): This.
//   2. Trigger: the f body returns this.g(); main body empty.
//   3. Assert: compile-time rejection anchored on the mismatched-types diagnostic; the bare g() spelling of the same call is rejected with the same diagnostic, so the this-qualified spelling must not bypass the check.

class C {
    func g(this @ local?): This @ local? { return this }
    func f(): This { return this.g() }
}

main(): Unit {}
