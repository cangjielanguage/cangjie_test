/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 2
// EXEC-PIPE-1: %compiler %cmp_opt %f 2>&1 | compare %f
// ASSERT: scan cannot convert an integer literal

// TC-TLO-120: ?F param not last negative
// Intent: Pin that trailing binds only the last param and arguments are not reordered by type match — the positional 2 lands on the ?F slot and reports a type error. Arguments reordered to pass = failure signal.
// Steps:
//   1. Declare: p(fn: ?(Int64)->Int64, a: Int64) — ?F in the first position.
//   2. Trigger: p(2) { i => i * 5 } — trailing binds the last Int64 param a; positional 2 lands on fn.
//   3. Assert: scan "cannot convert an integer literal" (reported by the type check after argument binding).

func p(fn: ?(Int64)->Int64, a: Int64): Int64 {
    if (let Some(g) <- fn) { g(a) } else { -1 }
}
main() {
    let r = p(2) { i => i * 5 }
    println(r)
}
