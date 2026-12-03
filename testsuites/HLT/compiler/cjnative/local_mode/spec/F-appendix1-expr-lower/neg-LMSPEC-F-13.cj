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

// neg-LMSPEC-F-13: A tuple subscript of an external @local! tuple is external
// Intent: With m = local! and e external, e[n] is external, so passing t[0] of an external @local! tuple parameter to sinkL(c: L @local!) must be rejected. A regression that internalizes the subscript result turns this case red.
// Steps:
//   1. Declare: external tuple-subscript externality against the @local! call rule.
//   2. Trigger: src(t: (L, L) @local!) returns sinkL(t[0]) with sinkL(c: L @local!); main body empty.
//   3. Assert: compile-time rejection anchored on `cannot pass argument of external @local!` (compile stage).

class L {
    let v: Int64
    init(this @ local!, x: Int64) { exclave { v = x } }
}
func sinkL(c: L @local!): Int64 { return c.v }
func src(t: (L, L) @local!): Int64 {
    return sinkL(t[0])
}
main(): Int64 { 0 }

