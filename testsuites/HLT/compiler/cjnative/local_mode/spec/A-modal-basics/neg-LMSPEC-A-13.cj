/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f -o %output  2>&1 | compare %f
// ASSERT: scan error

// neg-LMSPEC-A-13: The ~local! spelling is outside the mode grammar and must be rejected
// Intent: Pin that the mode production offers only ~a, a!, and a? — the combined ~local! spelling is not a degree and fails to compile; acceptance of the combined spelling turns this case red.
// Steps:
//   1. Declare: a variable typed with the combined spelling String @~local!.
//   2. Trigger: let a: String @~local! = "x".
//   3. Assert: compile must fail, scan "error" — any diagnostic, since the spelling is grammatically illegal.

func f() {
    let a: String @~local! = "x"
    println(a)
}
main(): Int64 { f(); 0 }
