/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f -o %output  2>&1 | compare %f
// ASSERT: scan cannot pass argument of external @local!

// neg-LMSPEC-E-07: An external @local! parameter passed to an @local! parameter is rejected
// Intent: Outside an exclave block a @local! parameter is external, and the call rule requires every argument of an @local! non-Copyable parameter to be internal, so sink(p) must be rejected. A regression that passes external arguments turns this case red.
// Steps:
//   1. Declare: the call rule against an external @local! argument (no exclave internalization).
//   2. Trigger: probe(p: C @ local!) returns sink(p) with sink(c: C @ local!); main calls probe(C() @ local!).
//   3. Assert: compile-time rejection anchored on `cannot pass argument of external @local!` (compile stage).

class C {
    var v: Int64
    init(this @ ~local) { v = 1 }
    init(this @ local!) { exclave { v = 7 } }
}

func sink(c: C @ local!): Int64 { return c.v }

func probe(p: C @ local!): Int64 {
    return sink(p)
}

main(): Int64 {
    return probe(C() @ local!)
}
