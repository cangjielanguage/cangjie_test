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
// ASSERT: scan 6

// TC-TLO-108: Trailing call nested in another call's argument
// Intent: Pin binding ownership — a trailing lambda in an outer call's argument position binds the inner callee, not swallowed by the outer call. Mis-binding to the outer breaks compilation or hands the lambda to outer, failing the case.
// Steps:
//   1. Declare: f(fn: ?(Int64)->Int64) — unwrap Some(g), call g(3), else -1.
//   2. Trigger: println(f { i => i * 2 }) — the trailing lambda hugs inner f.
//   3. Assert: scan 6 — callback ran and outer received the return value.

func f(fn: ?(Int64)->Int64): Int64 {
    if (let Some(g) <- fn) { g(3) } else { -1 }
}
main() {
    println(f { i => i * 2 })
}
