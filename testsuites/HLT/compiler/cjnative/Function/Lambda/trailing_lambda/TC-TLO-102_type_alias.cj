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

// TC-TLO-102: Option<alias<F>> type-alias spelling
// Intent: Pin that Option<alias> and Option<direct> are the same type — the judgment unwraps the alias and passes. An unresolved alias breaks compilation and fails the case.
// Steps:
//   1. Declare: type F = (Int64)->Int64; u(fn: Option<F>) — unwrap Some(g), call g(3), else -1.
//   2. Trigger: trailing u { i => i * 2 }, expect 6.
//   3. Assert: scan 6.

type F = (Int64)->Int64
func u(fn: Option<F>): Int64 {
    if (let Some(g) <- fn) { g(3) } else { -1 }
}
main() {
    let r = u { i => i * 2 }
    println(r)
}
