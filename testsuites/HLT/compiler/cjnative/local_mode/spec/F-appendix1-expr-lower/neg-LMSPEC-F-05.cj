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

// neg-LMSPEC-F-05: A demode field read is ~local and rejected at an @local! parameter
// Intent: Reading a demode field always yields T @~local even on a @local! instance, so passing it to sinkL(c: L @local!) must be rejected (@~local is not a submode of @local!). A regression that modes the read with the instance turns this case red.
// Steps:
//   1. Declare: demode field read ~local typing against an @local! call rule.
//   2. Trigger: w = W() @local!; r = sinkL(w.d) with sinkL(c: L @local!).
//   3. Assert: compile-time rejection anchored on `expected 'Class-L @local!', found 'Class-L'` (compile stage).

class L {
    let v: Int64
    init(this @ ~local, x: Int64) { v = x }
    init(this @ local!, x: Int64) { exclave { v = x } }
}
class W {
    demode var d: L
    init(this @ local!) { exclave { d = L(0) } }
}
func sinkL(c: L @local!): Int64 { return c.v }
main(): Int64 {
    let w = W() @local!
    let r = sinkL(w.d)
    println("${r}")
    0
}

