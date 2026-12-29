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
// ASSERT: scan finP=1
// ASSERT: scan finB=0
// ASSERT: scan finA=0
// ASSERT: scan h.f.c.v=42
// ASSERT: scan hr.f.v=51

// gc-issue-1392-demode-struct-member-gc-keepalive: GC keeps the class instance inside a demode struct member alive
// Intent: A CA instance stored inside Inner, which is stored in the demode member f of a @local! Holder, and a CB instance stored in the demode member f of a @local! HolderR, must be rooted: after allocation churn plus the CP witness being collected, finA and finB must stay 0, h.f.c.v must read 42, and hr.f.v must read 51. A demode-rooted instance being collected (finA=1 with h.f.c.v reading the post-finalizer -666, or finB=1) turns this case red.
// Steps:
//   1. Declare: class CA/CB/CP with finalizers bumping finA/finB/finP (CA also writes v = -666); struct Inner { let c: CA }; class Holder with demode let f: Inner and class HolderR with demode let f: CB, both this @local! constructors under exclave; global array sink for the churn allocations.
//   2. Trigger: build h = Holder(Inner(CA(42))) and hr = HolderR(CB(51)), allocate CP(99), churn 400 arrays of 256 KiB assigned to the global sink, wait up to 8 seconds for finP == 1; print finP, finB, finA, h.f.c.v, hr.f.v.
//   3. Assert: run prints finP=1, finB=0, finA=0, h.f.c.v=42, hr.f.v=51; finA=1 or h.f.c.v=-666 means the CA instance was collected, and finB=1 means the CB instance was collected.

import std.time.*

var finA: Int64 = 0
var finB: Int64 = 0
var finP: Int64 = 0
var sink: Array<UInt8> = []

class CA { var v: Int64 = 0; init(x: Int64) { v = x }; ~init() { finA += 1; this.v = -666 } }
class CB { var v: Int64 = 0; init(x: Int64) { v = x }; ~init() { finB += 1 } }
class CP { var v: Int64 = 0; init(x: Int64) { v = x }; ~init() { finP += 1 } }

struct Inner { let c: CA; init(x: CA) { c = x } }

class Holder {
    demode let f: Inner
    init(this @local!, i: Inner) { exclave { this.f = i } }
}
class HolderR {
    demode let f: CB
    init(this @local!, c: CB) { exclave { this.f = c } }
}

main(): Int64 {
    let h:  Holder  @local! = Holder(Inner(CA(42)))
    let hr: HolderR @local! = HolderR(CB(51))
    let _ = CP(99)

    var i: Int64 = 0
    while (i < 400) { sink = Array<UInt8>(262144, repeat: UInt8(i & 255)); i += 1 }
    let deadline = DateTime.now() + Duration.second * 8
    while (finP == 0 && DateTime.now() < deadline) { sleep(Duration.millisecond * 50) }

    println("finP=${finP}")
    println("finB=${finB}")
    println("finA=${finA}")
    println("h.f.c.v=${h.f.c.v}")
    println("hr.f.v=${hr.f.v}")
    0
}
