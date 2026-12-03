/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f -o %output  2>&1 | compare %f
// ASSERT: scan expected 'Class-L @local!', found 'Class-L @local?'

// neg-LMSPEC-F-14: A @local? tuple subscript result is rejected at an @local! parameter
// Intent: e[n] on a @local? tuple yields T @local?, so passing t[0] to sinkL(c: L @local!) must be rejected. A regression that accepts the @local? subscript argument turns this case red.
// Steps:
//   1. Declare: @local? tuple-subscript typing against an @local! call rule.
//   2. Trigger: t: (L, L) @local? = (L(1) @local!, L(2) @local!); r = sinkL(t[0]).
//   3. Assert: compile-time rejection anchored on `expected 'Class-L @local!', found 'Class-L @local?'` (compile stage).

class L {
    let v: Int64
    init(this @ local!, x: Int64) { exclave { v = x } }
}
func sinkL(c: L @local!): Int64 { return c.v }
main(): Int64 {
    let t: (L, L) @local? = (L(1) @local!, L(2) @local!)
    let r = sinkL(t[0])
    println("${r}")
    0
}

