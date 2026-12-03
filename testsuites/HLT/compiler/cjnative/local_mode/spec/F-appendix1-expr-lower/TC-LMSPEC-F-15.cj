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
// ASSERT: scan PASS-F-15

// TC-LMSPEC-F-15: A VArray element read follows the array mode; Copyable elements take any-mode writes
// Intent: Reading arr[n] off an internal @local! VArray stays internal (usable as an @local! argument), and for a @local! array of Copyable elements the element assignment accepts a right-hand side of any mode. A regression in either arm turns this case red.
// Steps:
//   1. Declare: VArray subscript read propagation and the Copyable-element write rule; the body sinks a read element and performs a Copyable-element write.
//   2. Trigger: W holds arr: VArray<B, $2> of non-Copyable B; sinkB(w.arr[0]) with sinkB(b: B @local!) compiles; WC holds carr: VArray<CP, $2> of Copyable CP and setElem(this @ local!, d: CP @ local!) performs this.carr[0] = d.
//   3. Assert: the run prints PASS-F-15 with r1=0 and wc.read()=0.

struct B { var v: Int64 = 0; init(this @ local!) { exclave { } } }
struct CP <: Copyable {
    var v: Int64 = 0
    init() {}
}
class W {
    var arr: VArray<B, $2>
    init(this @ local!, a: VArray<B, $2> @ local!) {
        exclave { this.arr = a }
    }
}
class WC {
    var carr: VArray<CP, $2>
    init(this @ local!, a: VArray<CP, $2> @ local!) {
        exclave { this.carr = a }
    }
    func setElem(this @ local!, d: CP @ local!) {
        this.carr[0] = d
    }
    func read(this @ local!): Int64 { return this.carr[0].v }
}
func sinkB(b: B @local!): Int64 { return b.v }
main(): Int64 {
    let w = W([B() @local!, B() @local!]) @local!
    let r1 = sinkB(w.arr[0])
    let wc = WC([CP(), CP()]) @local!
    wc.setElem(CP())
    println("PASS-F-15 ${r1} ${wc.read()}")
    0
}

