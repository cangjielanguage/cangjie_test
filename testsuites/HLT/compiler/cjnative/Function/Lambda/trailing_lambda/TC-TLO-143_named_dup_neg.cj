/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 2
// EXEC-PIPE-1: %compiler %cmp_opt %f 2>&1 | compare %f
// ASSERT: scan cannot appeared more than once

// TC-TLO-143: Dual named fn params + trailing name-collision negative
// Intent: Pin that trailing unconditionally binds the last param — with dual named params, the named arg a: and the trailing both land on the last param a, reporting a collision. Collision silently merged fails the case.
// Steps:
//   1. Declare: g(h!: (Int64)->Int64, a!: (Int64)->Int64).
//   2. Trigger: g(a: { t => t + 1 }) { t => t + 1 } — named arg for a, trailing also lands on a.
//   3. Assert: scan "cannot appeared more than once".

func g(h!: (Int64) -> Int64, a!: (Int64) -> Int64): Int64 {
    h(0) - a(2)
}
main() {
    let t = g(a: { t => t + 1 }) { t => t + 1 }
    println(t)
}
