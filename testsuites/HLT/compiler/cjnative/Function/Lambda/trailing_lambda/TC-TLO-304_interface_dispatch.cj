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
// ASSERT: scan 12

// TC-TLO-304: Interface virtual dispatch × ?F trailing
// Intent: Pin wrapping landing correctly after dispatch — interface method last param ?F; trailing via an interface variable dispatches by dynamic type and the wrapper lands in the implementation. Dispatch failure or wrong layers fails the case.
// Steps:
//   1. Declare: interface I's m(fn: ?(Int64)->Int64); struct S2 impl unwraps Some(g) and calls g(v) (v=3).
//   2. Trigger: let i: I = S2(); trailing i.m { x => x * 4 }.
//   3. Assert: scan 12.

interface I {
    func m(fn: ?(Int64)->Int64): Int64
}
struct S2 <: I {
    var v: Int64 = 3
    public func m(fn: ?(Int64)->Int64): Int64 {
        if (let Some(g) <- fn) { g(v) } else { -1 }
    }
}
main() {
    let i: I = S2()
    let r = i.m { x => x * 4 }
    println(r)
}
