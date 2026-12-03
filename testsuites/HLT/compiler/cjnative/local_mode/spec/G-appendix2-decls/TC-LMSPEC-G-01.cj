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
// ASSERT: scan LMSPEC-G-01-PASS v1=5 v2=5

// TC-LMSPEC-G-01: Copyable struct members take initialization expressions in both instance modes
// Intent: A struct member of Copyable type may carry an initialization expression, and with mixed-mode constructors (@~local and @local!) both instance modes construct and read the initialized member. A regression that rejects the initializer or either instantiation turns this case red.
// Steps:
//   1. Declare: the Copyable-member initializer rule with mixed-mode constructors; the body reads the member from both instances.
//   2. Trigger: S1 { var v: Int64 = 5; init(); init(this @ local!) { exclave { } } }; a: S1 @~local = S1() and b: S1 @local! = S1() @local!.
//   3. Assert: the run prints LMSPEC-G-01-PASS v1=5 v2=5.

struct S1 {
    var v: Int64 = 5
    init() { }
    init(this @ local!) { exclave { } }
}

main(): Int64 {
    let a: S1 @ ~local = S1()
    let b: S1 @ local! = S1() @ local!
    println("LMSPEC-G-01-PASS v1=${a.v} v2=${b.v}")
    0
}
