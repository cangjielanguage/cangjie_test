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
// ASSERT: scan LMSPEC-G-22-PASS f=42 p=42

// TC-LMSPEC-G-22: Interface members declare this modes and modal properties, implemented with the same modes
// Intent: Interface member functions and properties follow class rules: the interface declares func f(this @ local?) and prop p: Int64 @ local?, the implementing class uses the same this mode, and calls go through a @local! class receiver and an interface-typed @local? receiver. A regression in the interface declaration or implementation matching turns this case red.
// Steps:
//   1. Declare: interface this-mode function and modal property with a conforming implementation; the body calls both through two receivers.
//   2. Trigger: I22 { func f(this @ local?): Int64; prop p: Int64 @ local? }; C22 <: I22 implements public func f(this @ local?): Int64 { v } and public prop p: Int64 @ local? { get() { v } } with v = 42; c: C22 @ local! = C22() @ local! calls c.f() (expect 42); i: I22 @ local? = c reads i.p (expect 42).
//   3. Assert: the run prints LMSPEC-G-22-PASS f=42 p=42.

interface I22 {
    func f(this @ local?): Int64
    prop p: Int64 @ local?
}

class C22 <: I22 {
    var v: Int64 = 42
    init() { }
    init(this @ local!) { exclave { } }
    public func f(this @ local?): Int64 { v }
    public prop p: Int64 @ local? {
        get() { v }
    }
}

main(): Int64 {
    let c: C22 @ local! = C22() @ local!
    let i: I22 @ local? = c
    println("LMSPEC-G-22-PASS f=${c.f()} p=${i.p}")
    0
}
