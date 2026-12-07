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
// ASSERT: scan 2 3 4

// TC-TLO-103a: Three spellings of the same Option-wrapped function type
// Intent: Pin that ?F, parenthesized ?((T)->R), and Option<F> are one and the same type with identical judgment behavior — all three compile and behave the same with identical arguments. Any spelling failing to compile or behaving differently fails the case.
// Steps:
//   1. Declare: f1(fn: ?(Int64)->Int64), f2(fn: ?((Int64)->Int64)), f3(fn: Option<(Int64)->Int64>), each unwrapping fixed args 1/2/3.
//   2. Trigger: f1/f2/f3 each called with Some({ i => i + 1 }).
//   3. Assert: scan "2 3 4" — all three spellings compile and behave identically.

func f1(fn: ?(Int64)->Int64): Int64 { if (let Some(g) <- fn) { g(1) } else { -1 } }
func f2(fn: ?((Int64)->Int64)): Int64 { if (let Some(g) <- fn) { g(2) } else { -1 } }
func f3(fn: Option<(Int64)->Int64>): Int64 { if (let Some(g) <- fn) { g(3) } else { -1 } }
main() {
    let r1 = f1(Some({ i => i + 1 }))
    let r2 = f2(Some({ i => i + 1 }))
    let r3 = f3(Some({ i => i + 1 }))
    println("${r1} ${r2} ${r3}")
}
