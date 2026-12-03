/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f -o %output  2>&1 | compare %f
// ASSERT: scan cannot use exclave expression in try block

// neg-LMSPEC-E-26: An exclave in the try body of a function with a @local! parameter is rejected
// Intent: When a try expression appears in a function with an associated region parameter, the try body (b1) must not contain an exclave expression; the form must be rejected. A regression that accepts the try-body exclave turns this case red.
// Steps:
//   1. Declare: the exclave ban over the try body.
//   2. Trigger: probe(p: C @ local!) runs try { exclave { let _ = sink(p) } } catch (_: Exception) { }; main calls probe(C() @ local!).
//   3. Assert: compile-time rejection anchored on `cannot use exclave expression in try block` (compile stage).

class C {
    var v: Int64
    init(this @ ~local) { v = 1 }
    init(this @ local!) { exclave { v = 7 } }
}

func sink(c: C @ local!): Int64 { return c.v }

func probe(p: C @ local!): Unit {
    try {
        exclave { let _ = sink(p) }
    } catch (_: Exception) { }
}

main(): Int64 {
    probe(C() @ local!)
    return 0
}
