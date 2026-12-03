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
// ASSERT: scan PASS-F-12

// TC-LMSPEC-F-12: A tuple subscript e[n] carries the tuple's mode
// Intent: For e[n] on a tuple the element result is Tn @ m with m the tuple's mode: an internal @local! tuple's elements pass to an @local! parameter and bind to an @local? slot. A regression that mis-modes the subscript result turns this case red.
// Steps:
//   1. Declare: tuple-subscript mode propagation; the body sinks t[0] and binds t[1].
//   2. Trigger: t: (L, L) @local! = (L(1) @local!, L(2) @local!); r = sinkL(t[0]) with sinkL(c: L @local!) (expect 1); q: L @local? = t[1] (v=2).
//   3. Assert: the run prints PASS-F-12 with r=1 and q.v=2.

class L {
    let v: Int64
    init(this @ local!, x: Int64) { exclave { v = x } }
}
func sinkL(c: L @local!): Int64 { return c.v }
main(): Int64 {
    let t: (L, L) @local! = (L(1) @local!, L(2) @local!)
    let r = sinkL(t[0])
    let q: L @local? = t[1]
    println("PASS-F-12 ${r} ${q.v}")
    0
}

