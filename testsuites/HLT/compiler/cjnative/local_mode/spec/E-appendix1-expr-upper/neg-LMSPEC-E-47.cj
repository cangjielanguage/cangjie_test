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

// neg-LMSPEC-E-47: An exclave in a synchronized body is rejected with the desugared try-block message
// Intent: synchronized maps its body onto the desugared try body (b1), so the exclave ban applies through desugaring and the diagnostic is the try-block wording. A regression that drops the ban under desugaring turns this case red.
// Steps:
//   1. Declare: the exclave ban carried through synchronized desugaring.
//   2. Trigger: probe(p: C @ local!, lk: Mutex) runs synchronized(lk) { exclave { let _ = sink(p) } }; main calls probe(C() @ local!, Mutex()).
//   3. Assert: compile-time rejection anchored on `cannot use exclave expression in try block` (the desugared message; compile stage).

import std.sync.*

class C {
    var v: Int64
    init(this @ ~local) { v = 1 }
    init(this @ local!) { exclave { v = 7 } }
}

func sink(c: C @ local!): Int64 { return c.v }

func probe(p: C @ local!, lk: Mutex): Unit {
    synchronized(lk) {
        exclave { let _ = sink(p) }
    }
}

main(): Int64 {
    probe(C() @ local!, Mutex())
    return 0
}
