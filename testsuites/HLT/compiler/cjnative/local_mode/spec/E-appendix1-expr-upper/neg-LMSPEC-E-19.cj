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

// neg-LMSPEC-E-19: Tuple-pattern elements from an external @local! tuple are rejected at an @local! slot
// Intent: For an external @local! tuple instance, the elements bound by case (a, b) are @local?; passing a to sink(c: C @local!) must be rejected. A regression that accepts the sunk element turns this case red.
// Steps:
//   1. Declare: external-instance tuple-pattern degradation against the @local! call rule.
//   2. Trigger: probe(tp: (C, C) @ local!) matches case (a, b) => return sink(a); main calls probe((C() @local!, C() @local!)).
//   3. Assert: compile-time rejection anchored on `found 'Class-C @local?'` (compile stage).

class C {
    var v: Int64
    init(this @ ~local) { v = 1 }
    init(this @ local!) { exclave { v = 7 } }
}

func sink(c: C @ local!): Int64 { return c.v }

func probe(tp: (C, C) @ local!): Int64 {
    match (tp) {
        case (a, b) =>
            return sink(a)
    }
}

main(): Int64 {
    return probe((C() @ local!, C() @ local!))
}
