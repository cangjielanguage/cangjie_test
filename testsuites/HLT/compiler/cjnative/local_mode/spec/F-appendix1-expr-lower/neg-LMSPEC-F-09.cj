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

// neg-LMSPEC-F-09: A @local? argument is rejected at an @local! parameter
// Intent: An argument's mode must be a submode of the parameter slot's mode; @local? is not a submode of @local!, so sinkL(q) with q: L @local? must be rejected. A regression that accepts the @local? argument turns this case red.
// Steps:
//   1. Declare: the argument submode rule against a @local? argument.
//   2. Trigger: q: L @local? = L(1) @local!; r = sinkL(q) with sinkL(c: L @local!).
//   3. Assert: compile-time rejection anchored on `expected 'Class-L @local!', found 'Class-L @local?'` (compile stage).

class L {
    let v: Int64
    init(this @ local!, x: Int64) { exclave { v = x } }
}
func sinkL(c: L @local!): Int64 { return c.v }
main(): Int64 {
    let q: L @local? = L(1) @local!
    let r = sinkL(q)
    println("${r}")
    0
}

