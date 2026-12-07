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
// ASSERT: scan 3

// TC-TLO-109: Explicit partial wrap re-wrapped by one layer
// Intent: Pin the fill-missing-layers rule — a ?F value passed to a ??F param is wrapped exactly once more, yielding Some(Some(λ)). Over- or under-wrapping collapses the unwrap to -1 and fails the case.
// Steps:
//   1. Declare: h(cb: ??(Int64)->Int64) — double unwrap Some(Some(g)), call g(3), else -1.
//   2. Trigger: h(Some({ i => i })) — the argument carries a single Some layer.
//   3. Assert: scan 3 — unwrap branch hit after the fill; over/under-wrapping returns -1.

func h(cb: ??(Int64)->Int64): Int64 {
    if (let Some(Some(g)) <- cb) { g(3) } else { -1 }
}
main() {
    let r = h(Some({ i => i }))
    println(r)
}
