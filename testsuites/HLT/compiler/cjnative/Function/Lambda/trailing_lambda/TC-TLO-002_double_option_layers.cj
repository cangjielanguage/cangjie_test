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
// ASSERT: scan 9 3 3 -1 9

// TC-TLO-002: ??F per-layer wrapping assertion
// Intent: Pin that a trailing lambda reaches a ??F param as exactly Some(Some(λ)) — no more, no fewer layers; also covers the bare-lambda, explicit-full-wrap, partial-wrap and None forms on the same param. A missing or extra layer collapses the unwrap branch to -1 and fails the case.
// Steps:
//   1. Declare: h(cb: ??(Int64)->Int64) — if-let unwrap Some(Some(g)), call g(3), else -1.
//   2. Trigger: trailing h { i => i * 3 } (expect 9); bare-lambda h({ i => i * 3 }) (expect 9); explicit full wrap h(Some(Some({ i => i }))) (expect 3); partial wrap h(Some({ i => i })) (expect 3 — missing layer filled by the compiler); explicit None h(None) (expect -1).
//   3. Assert: scan "9 3 3 -1 9".

func h(cb: ??(Int64)->Int64): Int64 {
    if (let Some(Some(g)) <- cb) { g(3) } else { -1 }
}
main() {
    let r1 = h { i => i * 3 }
    let r2 = h(Some(Some({ i => i })))
    let r3 = h(Some({ i => i }))
    let r4 = h(None)
    let r5 = h({ i => i * 3 })
    println("${r1} ${r2} ${r3} ${r4} ${r5}")
}
