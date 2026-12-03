/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC: %compiler %cmp_opt %f -o %output
// RUN-EXEC-PIPE: %run %run_opt %output | compare %f
// ASSERT: scan 11 11 11 -1

// TC-TLO-001: Basic trailing call on ?F param — three-form comparison + None negative path
// Intent: Pin that trailing, bare-lambda-in-parens, and explicit-Some forms resolve identically with equal runtime values, with the lambda wrapped as Some and inferred per the stripped F; explicit None passes through unwrapped. Any value mismatch across the forms fails the case.
// Steps:
//   1. Declare: apply(v: Int64, cb: ?(Int64)->Int64) — if-let unwrap Some(g), call g(v), else -1 (per-layer assertion; compiling alone proves nothing).
//   2. Trigger: trailing apply(10) { x => x + 1 }, bare-lambda apply(10, { x => x + 1 }), explicit-Some apply(10, Some({ x: Int64 => x + 1 })); print values joined.
//   3. Assert: scan "11 11 11 -1" — first three forms pairwise equal, None yields -1.

func apply(v: Int64, cb: ?(Int64)->Int64): Int64 {
    if (let Some(g) <- cb) { g(v) } else { -1 }
}
main() {
    let r1 = apply(10) { x => x + 1 }
    let r2 = apply(10, { x => x + 1 })
    let r3 = apply(10, Some({ x: Int64 => x + 1 }))
    let r4 = apply(10, None)
    println("${r1} ${r2} ${r3} ${r4}")
}
