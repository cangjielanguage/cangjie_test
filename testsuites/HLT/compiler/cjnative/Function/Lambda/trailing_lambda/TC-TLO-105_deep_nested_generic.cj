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
// ASSERT: scan 14 3

// TC-TLO-105: Deep nesting with generic Option<Option<(T)->T>>
// Intent: Pin that deep Option wrapping composes with generic function types — T inferred correctly from the leading argument and double wrapping exact. Wrong T inference or wrong layers collapse the unwrap and fail the case.
// Steps:
//   1. Declare: g2<T>(a: T, fn: ??(T)->T) — double unwrap Some(Some(f)), call f(a), else a; gi<T>(a: T, fn: ?(T)->T) — single unwrap and call.
//   2. Trigger: trailing g2(2) { i => i * 7 } (T=Int64, expect 14), gi(1) { i => i * 3 } (expect 3).
//   3. Assert: scan "14 3".

func g2<T>(a: T, fn: ??(T)->T): T {
    if (let Some(Some(f)) <- fn) { f(a) } else { a }
}
func gi<T>(a: T, fn: ?(T)->T): T {
    if (let Some(f) <- fn) { f(a) } else { a }
}
main() {
    let r1 = g2(2) { i => i * 7 }
    let r2 = gi(1) { i => i * 3 }
    println("${r1} ${r2}")
}
