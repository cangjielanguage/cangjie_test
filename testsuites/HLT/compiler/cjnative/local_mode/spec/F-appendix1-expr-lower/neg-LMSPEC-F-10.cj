/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f -o %output  2>&1 | compare %f
// ASSERT: scan expected 'Class-L @local!', found 'Class-L'

// neg-LMSPEC-F-10: A ~local argument is rejected at an @local! parameter
// Intent: @~local is not a submode of @local!, so sinkL(g) with a ~local g must be rejected. A regression that accepts the ~local argument turns this case red.
// Steps:
//   1. Declare: the argument submode rule against a ~local argument.
//   2. Trigger: g = L(1) (~local, via init(this @ ~local)); r = sinkL(g) with sinkL(c: L @local!).
//   3. Assert: compile-time rejection anchored on `expected 'Class-L @local!', found 'Class-L'` (compile stage).

class L {
    let v: Int64
    init(this @ ~local, x: Int64) { v = x }
}
func sinkL(c: L @local!): Int64 { return c.v }
main(): Int64 {
    let g = L(1)
    let r = sinkL(g)
    println("${r}")
    0
}

