/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f -o %output 2>&1 | compare %f
// ASSERT: scan expected ';' or '<NL>', found '@'

// TC-LMSPEC-A-11: the mode production implements the local axis only — a
// unique-axis spelling is rejected at parse
// Intent: pin the implemented grammar boundary: `String @ unique?` does not
// parse under --enable-local-mode (the mode production admits the local axis;
// the spec's multi-axis spellings are not implemented). A compiler that
// implements the unique axis turns this case red.
// Steps:
//   1. Declare: one local of type String @ unique?.
//   2. Trigger: parse the declaration.
//   3. Assert: compile-time rejection anchored on the parse diagnostic
//      (`expected ';' or '<NL>', found '@'`).

func f() {
    let a: String @ unique? = "x"
    println(a)
}
main(): Int64 { f(); 0 }
