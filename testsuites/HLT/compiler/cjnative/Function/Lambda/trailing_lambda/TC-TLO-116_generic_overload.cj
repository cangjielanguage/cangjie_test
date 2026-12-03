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
// ASSERT: scan 20

// TC-TLO-116: Generic and non-generic ?F overloads coexist
// Intent: Pin that trailing does not change existing resolution rules — ov<T>(?(T)->T) and ov(?(Int64)->Int64) coexisting: concrete params preferred over generic params. Generic picked returns 10 and fails the case.
// Steps:
//   1. Declare: ov<T>(fn: ?(T)->T) returning 10; ov(fn: ?(Int64)->Int64) returning 20.
//   2. Trigger: trailing ov { i => i * 2 } (both T and Int64 match).
//   3. Assert: scan 20 — the concrete version wins.

func ov<T>(fn: ?(T)->T): Int64 { 10 }
func ov(fn: ?(Int64)->Int64): Int64 { 20 }
main() {
    let r = ov { i => i * 2 }
    println(r)
}
