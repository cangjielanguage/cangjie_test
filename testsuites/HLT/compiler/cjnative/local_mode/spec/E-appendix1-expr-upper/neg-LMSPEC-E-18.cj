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

// neg-LMSPEC-E-18: An associated value from an external @local! enum instance is rejected at an @local! slot
// Intent: For an external @local! enum instance, the associated value bound by Payload.P(c) is @local?; passing c to sink(c: C @local!) must be rejected. A regression that accepts the sunk associated value turns this case red.
// Steps:
//   1. Declare: external-instance enum-pattern degradation against the @local! call rule.
//   2. Trigger: probe(p: Payload @ local!) matches case Payload.P(c) => return sink(c) (other arm returns 0); main calls probe(Payload.P(C() @ local!)).
//   3. Assert: compile-time rejection anchored on `found 'Class-C @local?'` (compile stage).

class C {
    var v: Int64
    init(this @ ~local) { v = 1 }
    init(this @ local!) { exclave { v = 7 } }
}

enum Payload {
    P(C) | Empty
}

func sink(c: C @ local!): Int64 { return c.v }

func probe(p: Payload @ local!): Int64 {
    match (p) {
        case Payload.P(c) => return sink(c)
        case Payload.Empty => return 0
    }
}

main(): Int64 {
    return probe(Payload.P(C() @ local!))
}
