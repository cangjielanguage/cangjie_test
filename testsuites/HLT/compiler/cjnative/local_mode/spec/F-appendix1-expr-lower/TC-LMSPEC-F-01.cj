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
// ASSERT: scan PASS-F-01

// TC-LMSPEC-F-01: Instance field access propagates the receiver's mode
// Intent: For e.field the field's mode follows e: reading a non-Copyable field off an internal @local! receiver stays internal (usable as an @local! argument), and a @local? receiver reads its field normally. A regression that mis-propagates the receiver mode turns this case red.
// Steps:
//   1. Declare: member-access mode propagation; the body sinks both reads and compares values.
//   2. Trigger: w = W(B() @local!) @local! (internal receiver) and sinkB(w.f) with sinkB(b: B @local!) returns b.v (expect 0, the struct default); q: Q @local? = Q() built via init(this @local?) with field B() @local!, readQ(q: Q @local?) returns q.f.v (expect 0).
//   3. Assert: the run prints PASS-F-01 with r1=0 and r2=0.

struct B { var v: Int64 = 0; init(this @ local!) { exclave { } } }
class W {
    var f: B
    init(this @ local!, b: B @local!) { exclave { this.f = b } }
}
class Q {
    var f: B
    init(this @local?) { exclave { this.f = B() @local! } }
}
func sinkB(b: B @local!): Int64 { return b.v }
func readQ(q: Q @local?): Int64 { return q.f.v }
main(): Int64 {
    let w = W(B() @local!) @local!
    let r1 = sinkB(w.f)
    let q: Q @local? = Q()
    let r2 = readQ(q)
    println("PASS-F-01 r1=${r1} r2=${r2}")
    0
}

