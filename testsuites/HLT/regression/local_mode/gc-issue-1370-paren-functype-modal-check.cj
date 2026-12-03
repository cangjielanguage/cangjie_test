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

// gc-issue-1370-paren-functype-modal-check: parenthesized return type in a function type keeps the modal binding check
// Intent: Binding mkL (returning plain C) to a function-typed slot whose return type is modal and parenthesized, () -> (C) @local!, must be rejected: wrapping the result type in parentheses must not drop the @local! requirement. The binding compiling through turns this case red.
// Steps:
//   1. Declare: class C with a plain constructor and func mkL(): C.
//   2. Trigger: let a: () -> (C) @local! = mkL in main.
//   3. Assert: compile-time rejection anchored on the mismatched-types diagnostic; the bare spelling () -> C @local! hits the same modal binding check, so the parenthesized spelling must not be quieter.

class C {
    public init() { }
}
func mkL(): C { return C() }
main(): Int64 {
    // the function type wraps its return type in parentheses; the modal check must still fire
    let a: () -> (C) @local! = mkL
    0
}
