/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 1
// EXEC: %compiler %cmp_opt %f -o %output
// RUN-EXEC-PIPE: %run %run_opt %output | compare %f
// ASSERT: scan 2 7 11 107 8

// TC-TLO-301: Variadic × Option-wrapped element type — trailing/bare lambdas Some-wrapped per element
// Intent: Pin that the last variadic param Array<?F> (elements Option-wrapped function types) receiving trailing/bare lambdas wraps each one per element type ?F and collects them into the array (same wrapping rule as single-value params); leading args unchanged; paren and trailing mix; explicit Some elements match directly. An element landing as a bare function type fails Some-destructure and adds sentinel -100, failing the case.
// Steps:
//   1. Declare: v(fns: Array<?(Int64)->Int64>) per-element if-let unwrap Some(g) summing g(1), destructure-fail adds -100; v2(a: Int64, fns: Array<?(Int64)->Int64>) sums from a.
//   2. Trigger: trailing single element v { i => i * 2 } (expect 2, n=1); paren two bare lambdas v({ i => i * 3 }, { i => i * 4 }) (expect 7, n=2); leading + trailing v2(100) { i => i * 7 } (expect 107); paren-1 + trailing mix v({ i => i * 5 }) { i => i * 6 } (expect 11, n=2); explicit Some element v(Some({ i => i * 8 })) (expect 8).
//   3. Assert: scan "2 7 11 107 8" — any element unwrapped-not-Some adds -100, exposed by value diff; trailing rejected = whole-file compile fail.

func v(fns: Array<?(Int64) -> Int64>): Int64 {
    var s = 0
    for (f in fns) {
        if (let Some(g) <- f) { s += g(1) } else { s += -100 }
    }
    return s
}
func v2(a: Int64, fns: Array<?(Int64) -> Int64>): Int64 {
    var s = a
    for (f in fns) {
        if (let Some(g) <- f) { s += g(1) } else { s += -100 }
    }
    return s
}
main() {
    let r1 = v { i => i * 2 }
    let r2 = v({ i => i * 3 }, { i => i * 4 })
    let r3 = v({ i => i * 5 }) { i => i * 6 }
    let r4 = v2(100) { i => i * 7 }
    let r5 = v(Some({ i => i * 8 }))
    println("${r1} ${r2} ${r3} ${r4} ${r5}")
}
