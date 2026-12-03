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

// TC-TLO-115: Explicit Some picks the ?F overload
// Intent: Pin that an explicit-Some argument exact-matches the Option overload — argument shape matching parameter shape wins, independent of the trailing exact-F priority. Wrong pick returns 1002 and fails the case.
// Steps:
//   1. Declare: o(fn: F) (return fn(1) + 1000) first, o(fn: ?F) (unwrap g(1) else -1) last.
//   2. Trigger: o(Some({ i => i + 1 })).
//   3. Assert: scan 2 — the ?F version wins (mis-picking F gives 1002).

func o(fn: (Int64)->Int64): Int64 { fn(1) + 1000 }
func o(fn: ?(Int64)->Int64): Int64 {
    if (let Some(g) <- fn) { g(1) } else { -1 }
}
main() {
    let r = o(Some({ i => i + 1 }))
    println(r)
}
