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
// ASSERT: scan 1002

// TC-TLO-114: Overload declaration order independent
// Intent: Pin exact-match priority independent of declaration order — f(F) and f(?F) coexisting, trailing exact-matches f(F) (wrapping is a lower-priority implicit conversion); ?F declared first does not change it. Wrong overload returns 2 and fails the case.
// Steps:
//   1. Declare: o(fn: ?F) (unwrap g(1) else -1) first, o(fn: F) (return fn(1) + 1000) last.
//   2. Trigger: trailing o { i => i + 1 }.
//   3. Assert: scan 1002 — the F version wins (mis-picking ?F gives 2).

func o(fn: ?(Int64)->Int64): Int64 {
    if (let Some(g) <- fn) { g(1) } else { -1 }
}
func o(fn: (Int64)->Int64): Int64 { fn(1) + 1000 }
main() {
    let r = o { i => i + 1 }
    println(r)
}
