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
// ASSERT: scan 15

// TC-TLO-302: mut struct member × ?F trailing
// Intent: Pin that a mut member function receiving a trailing Option callback works — mut access rules and the new syntax do not conflict. mut conflict or callback skipped fails the case.
// Steps:
//   1. Declare: struct S — var v = 3; mut func m(fn: ?(Int64)->Int64) unwraps Some(g) and calls g(v), else -1.
//   2. Trigger: var s = S(); trailing s.m { i => i * 5 }.
//   3. Assert: scan 15.

struct S {
    var v: Int64 = 3
    mut func m(fn: ?(Int64)->Int64): Int64 {
        if (let Some(g) <- fn) { g(v) } else { -1 }
    }
}
main() {
    var s = S()
    let r = s.m { i => i * 5 }
    println(r)
}
