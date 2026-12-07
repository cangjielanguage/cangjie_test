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
// ASSERT: scan LMSPEC-G-17-PASS a=10 b=20 c1=30 c2=20

// TC-LMSPEC-G-17: Class member overloads pick by this mode before parameter types
// Intent: Class member overloads differing in this mode resolve by the receiver's mode with the same precedence as structs: @~local receiver picks 10, @local? receiver picks 20, @local! no-argument picks 30, @local! with an argument picks 20. A regression that prefers parameter specialization over this-mode matching turns this case red.
// Steps:
//   1. Declare: class overload resolution by this mode over parameter types; the body calls four receiver/argument combinations.
//   2. Trigger: C17 declares f(this @ ~local, s: String @ local?) = 10, f(this @ local?, s: String @ local?) = 20, f(this @ local!) = 30; a: C17 @~local calls f("x") (expect 10); b: C17 @local? = a calls f("y") (expect 20); c: C17 @local! calls f() (expect 30) and f("z") (expect 20).
//   3. Assert: the run prints LMSPEC-G-17-PASS a=10 b=20 c1=30 c2=20.

class C17 {
    init() { }
    init(this @ local!) { exclave { } }
    func f(this @ ~local, s: String @ local?): Int64 { 10 }
    func f(this @ local?, s: String @ local?): Int64 { 20 }
    func f(this @ local!): Int64 { 30 }
}

main(): Int64 {
    let a: C17 @ ~local = C17()
    let b: C17 @ local? = a
    let c: C17 @ local! = C17() @ local!
    let ra = a.f("x")
    let rb = b.f("y")
    let rc1 = c.f()
    let rc2 = c.f("z")
    println("LMSPEC-G-17-PASS a=${ra} b=${rb} c1=${rc1} c2=${rc2}")
    0
}
