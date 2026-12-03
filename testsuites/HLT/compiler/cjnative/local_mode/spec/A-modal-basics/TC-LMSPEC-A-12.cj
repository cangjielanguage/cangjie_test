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

// TC-LMSPEC-A-12: the mode production implements the local axis only — an
// immutable-axis spelling is rejected at parse
// Intent: pin the implemented grammar boundary: `String @ immutable!` does not
// parse under --enable-local-mode (the mode production admits the local axis;
// the spec's multi-axis spellings are not implemented). A compiler that
// implements the immutable axis turns this case red.
// Steps:
//   1. Declare: one local of type String @ immutable!.
//   2. Trigger: parse the declaration.
//   3. Assert: compile-time rejection anchored on the parse diagnostic
//      (`expected ';' or '<NL>', found '@'`).

func f() {
    let b: String @ immutable! = "y"
    println(b)
}
main(): Int64 { f(); 0 }
