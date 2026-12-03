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

// gc-issue-1340-macro-param-modal-annotation: a mode annotation on a macro declaration parameter is rejected
// A macro declaration parameters must be @~local; the annotation Tokens @ local? on the macro
// parameter is outside the grammar and must be rejected. Failure signal: if the macro declaration
// position stops checking parameter mode annotations again, the macro compiles and this case turns
// red.
// Steps:
//   1. Declare: macro package probe167 declaring public macro MpGrid(x: Tokens @ local?): Tokens.
//   2. Trigger: compile the file.
//   3. Assert: compilation fails with "unexpected modal type here" (compile stage); mapped to the EXEC-PIPE-1 scan line.
macro package probe167

import std.ast.*

public macro MpGrid(x: Tokens @ local?): Tokens {
    return quote(a)
}

main(): Int64 {
    println("TRACE_OK")
    return 0
}
