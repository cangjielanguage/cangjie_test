/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f -o %output  2>&1 | compare %f
// ASSERT: scan expected ';' or '<NL>', found 'local'

// neg-LMSPEC-A-01: Writing two degrees of the same mode axis is rejected
// Intent: Pin that in a modal type each mode axis occurs at most once, so String @ local? local! fails to compile; a compiler accepting the doubled spelling turns this case red.
// Steps:
//   1. Declare: the violating type spelling itself is the surface — a variable typed String @ local? local!.
//   2. Trigger: let a: String @ local? local! = "x".
//   3. Assert: compile must fail, scan "expected ';' or '<NL>', found 'local'" — the parser rejects the second degree on the same axis.

func f() {
    let a: String @ local? local! = "x"
    println(a)
}
main(): Int64 { f(); 0 }
