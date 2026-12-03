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

// neg-LMSPEC-E-17: A type-pattern binding from an external selector is rejected at an @local! slot
// Intent: For an external @local! selector, the type-pattern binding y: C is @local?; passing it to sink(c: C @local!) must be rejected. A regression that accepts the sunk type-pattern binding turns this case red.
// Steps:
//   1. Declare: external-selector type-pattern degradation against the @local! call rule.
//   2. Trigger: probe(p: C @ local!) computes z = match (p) { case y: C => y } and returns sink(z); main calls probe(C() @ local!).
//   3. Assert: compile-time rejection anchored on `found 'Class-C @local?'` (compile stage).

class C {
    var v: Int64
    init(this @ ~local) { v = 1 }
    init(this @ local!) { exclave { v = 7 } }
}

func sink(c: C @ local!): Int64 { return c.v }

func probe(p: C @ local!): Int64 {
    let z = match (p) { case y: C => y }
    return sink(z)
}

main(): Int64 {
    return probe(C() @ local!)
}
