/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 2
// EXEC-PIPE-1: %compiler %cmp_opt %f 2>&1 | compare %f
// ASSERT: scan trailing closure can only be used on function calls with function or variable names

// TC-TLO-118: Paren callee negative
// Intent: Pin that trailing closure only applies to named-entity calls — a (g) paren-wrapped callee is rejected. Accepted = named-entity judgment loosened, failing the case.
// Steps:
//   1. Declare: f(fn: F); g = f gives a function-value variable.
//   2. Trigger: (g) { i => i * 2 } — the callee is a paren expression.
//   3. Assert: scan "trailing closure can only be used on function calls with function or variable names".

func f(fn: (Int64)->Int64): Int64 { fn(3) }
main() {
    let g = f
    let r = (g) { i => i * 2 }
    println(r)
}
