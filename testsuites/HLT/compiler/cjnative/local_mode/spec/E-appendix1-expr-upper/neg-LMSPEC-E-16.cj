/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f -o %output  2>&1 | compare %f
// ASSERT: scan found 'Class-C @local?'

// neg-LMSPEC-E-16: A binding from an external @local! selector is rejected at an @local! slot
// Intent: When the match selector is external @local!, the binding y degrades to @local? and can never be used as @local!, so passing it to sink(c: C @local!) must be rejected, blocking external-to-internal laundering. A regression that accepts the sunk binding turns this case red.
// Steps:
//   1. Declare: external-selector binding degradation against the @local! call rule.
//   2. Trigger: probe(p: C @ local!) computes z = match (p) { case y => y } and returns sink(z) with sink(c: C @ local!); main calls probe(C() @ local!).
//   3. Assert: compile-time rejection anchored on `found 'Class-C @local?'` (compile stage).

class C {
    var v: Int64
    init(this @ ~local) { v = 1 }
    init(this @ local!) { exclave { v = 7 } }
}

func sink(c: C @ local!): Int64 { return c.v }

func probe(p: C @ local!): Int64 {
    let z = match (p) { case y => y }
    return sink(z)
}

main(): Int64 {
    return probe(C() @ local!)
}
