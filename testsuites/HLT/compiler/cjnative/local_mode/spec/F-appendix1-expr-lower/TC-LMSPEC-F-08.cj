/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC: %compiler %cmp_opt --experimental --enable-local-mode %f -o %output
// RUN-EXEC-PIPE: %run %run_opt %output %run_args | compare %f
// ASSERT: scan PASS-F-08

// TC-LMSPEC-F-08: The argument submode matrix holds for @local! and @local? parameter slots
// Intent: A call argument's mode must be a submode of the parameter slot's mode, and an @local! non-Copyable argument must additionally be internal. All four legal legs compile and run: internal @local! to @local!, internal @local! to @local?, ~local to @local?, and @local? to @local?. A regression in any leg turns this case red.
// Steps:
//   1. Declare: the call-argument submode law; the body runs four sink calls and prints their values.
//   2. Trigger: a = L(1) @local!: sinkL(a) (expect 1) and sinkQ(a) (expect 1); g = G(2) (~local): sinkQG(g) (expect 2); q: L @local? = L(3) @local!: sinkQ(q) (expect 3).
//   3. Assert: the run prints PASS-F-08 with r1=1 r2=1 r3=2 r4=3.

class L {
    let v: Int64
    init(this @ local!, x: Int64) { exclave { v = x } }
}
class G {
    let v: Int64
    init(this @ ~local, x: Int64) { v = x }
}
func sinkL(c: L @local!): Int64 { return c.v }
func sinkQ(c: L @local?): Int64 { return c.v }
func sinkQG(c: G @local?): Int64 { return c.v }
main(): Int64 {
    let a = L(1) @local!
    let r1 = sinkL(a)
    let r2 = sinkQ(a)
    let g = G(2)
    let r3 = sinkQG(g)
    let q: L @local? = L(3) @local!
    let r4 = sinkQ(q)
    println("PASS-F-08 ${r1} ${r2} ${r3} ${r4}")
    0
}

