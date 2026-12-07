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
// ASSERT: scan LMSPEC-G-15-PASS om=1 loc=2 any=3

// TC-LMSPEC-G-15: Class member functions: omitted this is @~local, submode receivers reach the method
// Intent: A class member function without a this specifier is this @~local and a receiver reaches it when its mode is a submode of the declared this mode: a @local! receiver reaches this @local! and this @local? methods, a ~local receiver reaches the omitted one. A regression in any leg turns this case red.
// Steps:
//   1. Declare: class member-function this-mode declaration and submode reachability; the body calls three methods from two receivers.
//   2. Trigger: C15 { func omitted(): Int64 { 1 }; func localOnly(this @ local!): Int64 { 2 }; func anyMode(this @ local?): Int64 { 3 } }; a: C15 @~local calls omitted() (expect 1); l: C15 @local! = C15() @local! calls localOnly() (expect 2) and anyMode() (expect 3).
//   3. Assert: the run prints LMSPEC-G-15-PASS om=1 loc=2 any=3.

class C15 {
    init() { }
    init(this @ local!) { exclave { } }
    func omitted(): Int64 { 1 }
    func localOnly(this @ local!): Int64 { 2 }
    func anyMode(this @ local?): Int64 { 3 }
}

main(): Int64 {
    let a: C15 @ ~local = C15()
    let om = a.omitted()
    let l: C15 @ local! = C15() @ local!
    let loc = l.localOnly()
    let any = l.anyMode()
    println("LMSPEC-G-15-PASS om=${om} loc=${loc} any=${any}")
    0
}
