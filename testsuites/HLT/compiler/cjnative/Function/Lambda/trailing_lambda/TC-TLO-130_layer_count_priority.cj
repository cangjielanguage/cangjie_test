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
// ASSERT: scan 2

// TC-TLO-130: ?F × ??F — fewer-layer candidate wins
// Intent: Pin layer priority with no exact-F candidate — with ?F × ??F coexisting, trailing picks the fewer-layer candidate (?F version). Mis-picking the ??F version returns -2 and fails the case.
// Steps:
//   1. Declare: o(fn: ?F) unwrap g(1) else -1; o(fn: ??F) double-unwrap g(1) else -2.
//   2. Trigger: trailing o { i => i + 1 }.
//   3. Assert: scan 2 — the ?F version wins.

func o(fn: ?(Int64)->Int64): Int64 { if (let Some(g) <- fn) { g(1) } else { -1 } }
func o(fn: ??(Int64)->Int64): Int64 { if (let Some(Some(g)) <- fn) { g(1) } else { -2 } }
main() {
    let r = o { i => i + 1 }
    println(r)
}
