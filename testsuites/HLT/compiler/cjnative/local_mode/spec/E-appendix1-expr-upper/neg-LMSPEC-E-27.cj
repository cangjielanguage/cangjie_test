/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f -o %output  2>&1 | compare %f
// ASSERT: scan cannot use exclave expression in catch block

// neg-LMSPEC-E-27: An exclave in the catch body of a function with a @local! parameter is rejected
// Intent: The catch body (b2) of a try in a function with an associated region must not contain an exclave expression; the form must be rejected. A regression that accepts the catch-body exclave turns this case red.
// Steps:
//   1. Declare: the exclave ban over the catch body.
//   2. Trigger: probe(p: C @ local!) runs try { let _ = p.v } catch (_: Exception) { exclave { let _ = sink(p) } }; main calls probe(C() @ local!).
//   3. Assert: compile-time rejection anchored on `cannot use exclave expression in catch block` (compile stage).

class C {
    var v: Int64
    init(this @ ~local) { v = 1 }
    init(this @ local!) { exclave { v = 7 } }
}

func sink(c: C @ local!): Int64 { return c.v }

func probe(p: C @ local!): Unit {
    try {
        let _ = p.v
    } catch (_: Exception) {
        exclave { let _ = sink(p) }
    }
}

main(): Int64 {
    probe(C() @ local!)
    return 0
}
