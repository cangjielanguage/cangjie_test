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
// ASSERT: scan 42 20

// TC-TLO-104: CFunc and Option<CFunc> both pass the trailing judgment
// Intent: Pin that CFunc counts as a function type for trailing — both the Option-wrapped and bare-CFunc paths compile and execute; raw CFunc calls require unsafe. Either path rejected fails the case.
// Steps:
//   1. Declare: w(fn: Option<CFunc<(Int64) -> Int64>>) — unwrap Some(h), unsafe { h(1) }, else 0; w2(fn: CFunc<(Int64) -> Int64>) — unsafe { fn(2) }.
//   2. Trigger: trailing w { x => x + 41 } (expect 42), w2 { x => x * 10 } (expect 20).
//   3. Assert: scan "42 20".

func w(fn: Option<CFunc<(Int64) -> Int64>>): Int64 {
    if (let Some(h) <- fn) { unsafe { h(1) } } else { 0 }
}
func w2(fn: CFunc<(Int64) -> Int64>): Int64 {
    unsafe { fn(2) }
}
main() {
    let r1 = w { x => x + 41 }
    let r2 = w2 { x => x * 10 }
    println("${r1} ${r2}")
}
