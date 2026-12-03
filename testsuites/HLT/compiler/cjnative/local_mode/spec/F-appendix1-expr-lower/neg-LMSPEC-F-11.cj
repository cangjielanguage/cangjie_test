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

// neg-LMSPEC-F-11: An external @local! argument passed bare to an @local! parameter is rejected
// Intent: An @local! non-Copyable argument must be internal; an external @local! parameter passed directly (bare spelling, no exclave internalization) violates the call rule and must be rejected. A regression that accepts the bare external argument turns this case red.
// Steps:
//   1. Declare: the internal-argument requirement of the call rule against a bare external parameter.
//   2. Trigger: src(x: L @local!) returns sinkL(x) with sinkL(c: L @local!); main body empty.
//   3. Assert: compile-time rejection anchored on `cannot pass argument of external @local!` (compile stage).

class L {
    let v: Int64
    init(this @ local!, x: Int64) { exclave { v = x } }
}
func sinkL(c: L @local!): Int64 { return c.v }
func src(x: L @local!): Int64 {
    return sinkL(x)
}
main(): Int64 { 0 }

