/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 2
// EXEC: %compiler %cmp_opt %f -o %output
// RUN-EXEC-PIPE: %run %run_opt %output | compare %f
// ASSERT: scan ok

// TC-TLO-127b: Fn-variable empty-paren + trailing legal side
// Intent: Pin the named-entity boundary — g2()'s empty parens are the argument list and the trailing { } binds its only param; the callee g2 is a named variable, hence legal. The legal call rejected fails the case.
// Steps:
//   1. Declare: g(fn: ()->Unit); g2 = if (true) { g } else { g } gives a function-type variable.
//   2. Trigger: g2() { println("ok") } — empty parens as the argument list, trailing binds the only param.
//   3. Assert: scan "ok" — callback executed.

func g(fn: ()->Unit) { fn() }
main() {
    let g2 = if (true) { g } else { g }
    g2() { println("ok") }
}
