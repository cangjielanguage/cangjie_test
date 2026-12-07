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
// ASSERT: scan LMSPEC-G-06-PASS om=1 any=2 loc=3

// TC-LMSPEC-G-06: An omitted this specifier means this @~local; submode receivers reach the method
// Intent: An instance member function without a this mode specifier is this @~local, the specifier occupies no argument slot, and a receiver reaches the method when its mode is a submode of the declared this mode: a @local! receiver reaches this @local? and omitted methods, a ~local receiver reaches the omitted one. A regression in any leg turns this case red.
// Steps:
//   1. Declare: member-function this-mode declaration and submode reachability; the body calls three methods from two receivers.
//   2. Trigger: S6 { func omitted(): Int64 { 1 }; func anyMode(this @ local?): Int64 { 2 }; func localOnly(this @ local!): Int64 { 3 } }; a: S6 @~local calls omitted() (expect 1) and anyMode() (expect 2); l: S6 @local! = S6() @local! calls localOnly() (expect 3).
//   3. Assert: the run prints LMSPEC-G-06-PASS om=1 any=2 loc=3.

struct S6 {
    init() { }
    init(this @ local!) { exclave { } }
    func omitted(): Int64 { 1 }
    func anyMode(this @ local?): Int64 { 2 }
    func localOnly(this @ local!): Int64 { 3 }
}

main(): Int64 {
    let a: S6 @ ~local = S6()
    let om = a.omitted()
    let any = a.anyMode()
    let l: S6 @ local! = S6() @ local!
    let loc = l.localOnly()
    println("LMSPEC-G-06-PASS om=${om} any=${any} loc=${loc}")
    0
}
