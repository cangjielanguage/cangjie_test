/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f -o %output  2>&1 | compare %f
// ASSERT: scan mismatched types
// ASSERT: scan expected 'Tuple<Class-C, Class-C> @local!', found 'Tuple<Class-C, Class-C> @local?'
// ASSERT: scan expected 'Struct-Array<Class-C> @local!', found 'Struct-Array<Class-C> @local?'

// neg-LMSPEC-E-04: External @local! elements are rejected in @local! tuple and array literals
// Intent: When a tuple or array literal is annotated @local!, every element must be internal; an external @local! parameter used as a tuple element and as an array element must be rejected in both shapes. A regression that accepts either shape turns this case red.
// Steps:
//   1. Declare: the all-internal rule for @local! tuple/array literals against an external element.
//   2. Trigger: probeT(p: C @ local!) binds t: (C, C) @local! = (p, p); probeA(p: C @ local!) binds a: Array<C> @local! = [p, p].
//   3. Assert: compile-time rejection anchored on the element mismatch: a literal of external @local! elements is inferred @local? and does not meet the @local! annotation (compile stage).

class C {
    var v: Int64
    init(this @ ~local) { v = 1 }
    init(this @ local!) { exclave { v = 7 } }
}

func probeT(p: C @ local!): Int64 {
    let t: (C, C) @ local! = (p, p)
    return t[0].v
}

func probeA(p: C @ local!): Int64 {
    let a: Array<C> @ local! = [p, p]
    return a[0].v
}

main(): Int64 {
    return probeT(C() @ local!) + probeA(C() @ local!)
}
