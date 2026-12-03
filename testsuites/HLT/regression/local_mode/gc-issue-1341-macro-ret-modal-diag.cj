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

// gc-issue-1341-macro-ret-modal-diag: a modal return type on a macro declaration fails with a proper diagnostic
// A macro declaration return type must be @~local, so a return type Tokens @ local? fails compilation
// with a diagnostic that carries its own message text. Failure signal: if the diagnostic degrades to
// an empty hint again (blank message body above the caret), the anchored text disappears and this
// case turns red.
// Steps:
//   1. Declare: macro package probe167 declaring public macro MpGrid(x: Tokens): Tokens @ local?.
//   2. Trigger: compile the file.
//   3. Assert: compilation fails with "unexpected modal type here" (compile stage); mapped to the EXEC-PIPE-1 scan line.
macro package probe167

import std.ast.*

public macro MpGrid(x: Tokens): Tokens @ local? {
    return quote(a)
}

main(): Int64 {
    println("TRACE_OK")
    return 0
}
