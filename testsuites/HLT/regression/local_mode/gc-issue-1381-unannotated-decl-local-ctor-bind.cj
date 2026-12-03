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

// gc-issue-1381-unannotated-decl-local-ctor-bind: unannotated declaration with only a @local! constructor is rejected for a non-Copyable struct
// Intent: let t = T2() with struct T2 having only a this @local! constructor must be rejected: the unannotated slot defaults to @~local, the auto-selected @local! constructor builds a @local! value, and a non-Copyable value cannot bind there. The silent auto-selection compiling through turns this case red.
// Steps:
//   1. Declare: struct T2 with let v: Int64 and init(this @local!) writing v under exclave.
//   2. Trigger: let t = T2() in main.
//   3. Assert: compile-time rejection anchored on the mismatched-types diagnostic; the explicitly annotated spellings let t: T2 = T2() @local! and let t: T2 @~local = T2() @local! are rejected with the same diagnostic, so the unannotated form must not be quieter.

struct T2 {
    let v: Int64
    init(this @local!) { exclave { this.v = 7 } }
}

main(): Int64 {
    // t carries no type annotation, so the slot defaults to T2 @~local while only a @local! constructor exists
    let t = T2()
    return 0
}
