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
// ASSERT: scan 6 6 6 6

// TC-TLO-107: Static/local functions × F and ?F
// Intent: Pin trailing on static members and local functions, with the ?F element type not failing by caller shape. Any cell failing to compile or callback not run fails the case.
// Steps:
//   1. Declare: class C with static sm(fn: F) direct call and static smo(fn: ?F) unwrapping Some(g) and calling g(3); main-local inner(fn: F) and innero(fn: ?F) of the same shapes.
//   2. Trigger: trailing C.sm { i => i * 2 }, inner { i => i * 2 }, C.smo { i => i * 2 }, innero { i => i * 2 } — each receives fn(3).
//   3. Assert: scan "6 6 6 6" — all four cells pass.

class C {
    static func sm(fn: (Int64)->Int64): Int64 { fn(3) }
    static func smo(fn: ?(Int64)->Int64): Int64 {
        if (let Some(g) <- fn) { g(3) } else { -1 }
    }
}
main() {
    func inner(fn: (Int64)->Int64): Int64 { fn(3) }
    func innero(fn: ?(Int64)->Int64): Int64 {
        if (let Some(g) <- fn) { g(3) } else { -1 }
    }
    let r1 = C.sm { i => i * 2 }
    let r2 = inner { i => i * 2 }
    let r3 = C.smo { i => i * 2 }
    let r4 = innero { i => i * 2 }
    println("${r1} ${r2} ${r3} ${r4}")
}
