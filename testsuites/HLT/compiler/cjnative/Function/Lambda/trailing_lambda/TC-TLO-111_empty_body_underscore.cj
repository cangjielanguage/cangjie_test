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
// ASSERT: scan 1 42

// TC-TLO-111: Explicit => empty body and _ placeholder param
// Intent: Pin two boundary spellings of stripped-F inference — explicit => empty body { => } (Unit input) and _ placeholder (ignore input) both infer legally. Either rejected or mis-inferred fails the case.
// Steps:
//   1. Declare: u(fn: ?()->Unit) — unwrap, call g(), return 1, else 0; u2(fn: ?(Int64)->Int64) — unwrap, call g(7), else -1.
//   2. Trigger: trailing u { => } (expect 1) and u2 { _ => 42 } (expect 42).
//   3. Assert: scan "1 42".

func u(fn: ?()->Unit): Int64 {
    if (let Some(g) <- fn) { g(); 1 } else { 0 }
}
func u2(fn: ?(Int64)->Int64): Int64 {
    if (let Some(g) <- fn) { g(7) } else { -1 }
}
main() {
    let r1 = u { => }
    let r2 = u2 { _ => 42 }
    println("${r1} ${r2}")
}
