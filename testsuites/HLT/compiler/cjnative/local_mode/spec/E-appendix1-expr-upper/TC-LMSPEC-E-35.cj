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
// ASSERT: scan PASS-E-35

// TC-LMSPEC-E-35: this and super follow the declared this mode specifier
// Intent: In instance member functions, this and super take the mode of the declared this mode specifier: a this @local? method reads super.bv and this.dv from a @local? receiver, a this @local! method reads this.v from a @local! receiver. A regression that mis-modes this or super turns this case red.
// Steps:
//   1. Declare: the this/super mode law in member functions; the body calls one method per mode and compares results.
//   2. Trigger: D.readS(this @ local?) returns super.bv + this.dv, called on d: D @local? (expect 10); E2.m(this @ local!) returns this.v, called on e: E2 @local! (expect 7).
//   3. Assert: the run prints PASS-E-35 exactly when s == 10 and t == 7.

open class B {
    var bv: Int64
    init() { bv = 7 }
}

class D <: B {
    var dv: Int64
    init() { super(); dv = 3 }
    func readS(this @ local?): Int64 { return super.bv + this.dv }
}

class E2 {
    var v: Int64
    init(this @ ~local) { v = 1 }
    init(this @ local!) { exclave { v = 7 } }
    func m(this @ local!): Int64 { return this.v }
}

main(): Int64 {
    let d: D @ local? = D()
    let s = d.readS()
    let e: E2 @ local! = E2() @ local!
    let t = e.m()
    if (s == 10 && t == 7) {
        println("PASS-E-35")
    } else {
        println("BAD-E-35")
    }
    return 0
}
