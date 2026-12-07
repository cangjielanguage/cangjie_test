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
// ASSERT: scan LMSPEC-G-07-PASS a=10 b=20 c1=30 c2=20

// TC-LMSPEC-G-07: The this mode specifier takes precedence over parameter types in overload pick
// Intent: Among struct member overloads differing in this mode, the receiver's mode picks: a @~local receiver picks the this @~local overload (10), a @local? receiver picks the this @local? overload (20), a @local! receiver with no argument picks the this @local! overload (30), and a @local! receiver with an argument picks the this @local? overload (20, @local! being a submode of @local?). A regression that prefers parameter specialization over this-mode matching turns this case red.
// Steps:
//   1. Declare: overload resolution by this mode over parameter types; the body calls four receiver/argument combinations.
//   2. Trigger: S7 declares f(this @ ~local, s: String @ local?) = 10, f(this @ local?, s: String @ local?) = 20, f(this @ local!) = 30; a: S7 @~local calls f("x") (expect 10); b: S7 @local? = a calls f("y") (expect 20); c: S7 @local! calls f() (expect 30) and f("z") (expect 20).
//   3. Assert: the run prints LMSPEC-G-07-PASS a=10 b=20 c1=30 c2=20.

struct S7 {
    init() { }
    init(this @ local!) { exclave { } }
    func f(this @ ~local, s: String @ local?): Int64 { 10 }
    func f(this @ local?, s: String @ local?): Int64 { 20 }
    func f(this @ local!): Int64 { 30 }
}

main(): Int64 {
    let a: S7 @ ~local = S7()
    let b: S7 @ local? = a
    let c: S7 @ local! = S7() @ local!
    let ra = a.f("x")
    let rb = b.f("y")
    let rc1 = c.f()
    let rc2 = c.f("z")
    println("LMSPEC-G-07-PASS a=${ra} b=${rb} c1=${rc1} c2=${rc2}")
    0
}
