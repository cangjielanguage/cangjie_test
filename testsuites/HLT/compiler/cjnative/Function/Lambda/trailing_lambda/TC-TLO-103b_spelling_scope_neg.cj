/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 2
// EXEC-PIPE-1: %compiler %cmp_opt %f 2>&1 | compare %f
// ASSERT: scan mismatched types

// TC-TLO-103b: A lambda with explicit ?Int64 input cannot pass a ?(Int64)->Int64 param
// Intent: Pin that ? scopes over the whole function type, not the parameter — the ?-spelled param expects an (Int64)->Int64 lambda wrapped by ?, not one taking ?Int64. If the argument is accepted, the ?-scope implementation deviates and the case fails.
// Steps:
//   1. Declare: f1(fn: ?(Int64)->Int64).
//   2. Trigger: f1({ x: ?Int64 => 1 }) — a lambda with explicit ?Int64 input.
//   3. Assert: scan "mismatched types" (rejected at the argument type-check).

func f1(fn: ?(Int64)->Int64): Int64 { if (let Some(g) <- fn) { g(1) } else { -1 } }
main() {
    let r = f1({ x: ?Int64 => 1 })
    println(r)
}
