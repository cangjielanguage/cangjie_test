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
// ASSERT: scan GC1348_OK

// gc-issue-1348-copyable-struct-iface-member-churn: @~local Copyable struct stored through an interface-typed member survives allocation churn
// Intent: A @~local Copyable struct S value assigned into the interface-typed member x of a @local! class C must stay intact through heavy allocation, so c.x.get() observes 42 after the churn loop. A corrupted copy into the member or a lost reference turns this case red.
// Steps:
//   1. Declare: interface I with a this @ local! getter; struct S <: I & Copyable with a @local! constructor writing v under exclave; class C holding member x: I initialized under exclave.
//   2. Trigger: c.x = S(42) @~local, then allocate two million Junk instances to churn the heap, then read c.x.get().
//   3. Assert: run prints GC1348_OK (getter observes 42); a runtime crash or the GC1348_BAD marker fails the case.

interface I { func get(this @ local!): Int64 }
struct S <: I & Copyable {
    public let v: Int64
    public init(v: Int64) { this.v = v }
    public init(this @ local!, v: Int64) {
        exclave { this.v = v }
    }
    public func get(this @ local!): Int64 { return this.v }
}
class C {
    var x: I
    init(this @ local!) {
        exclave { x = S(-1) @local! }
    }
}
class Junk {
    var a: Int64
    init() { a = 119304647 }
}
main(): Int64 {
    let c = C() @local!
    c.x = S(42) @~local
    var sum: Int64 = 0
    var i: Int64 = 0
    while (i < 2000000) {
        let j = Junk()
        sum = sum + j.a
        i = i + 1
    }
    let got = c.x.get()
    if (got == 42) { println("GC1348_OK") } else { println("GC1348_BAD") }
    return 0
}
