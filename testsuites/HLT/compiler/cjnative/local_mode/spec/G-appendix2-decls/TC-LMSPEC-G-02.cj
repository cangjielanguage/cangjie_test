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
// ASSERT: scan LMSPEC-G-02-PASS w1=1 w2=1

// TC-LMSPEC-G-02: demode non-Copyable members take a ~local initialization expression
// Intent: A member modified demode may carry an initialization expression of ~local type even though its type is non-Copyable, and both instance modes construct and read it. A regression that rejects the demode initializer or either instantiation turns this case red.
// Steps:
//   1. Declare: the demode-member initializer rule with mixed-mode constructors; the body reads the member from both instances.
//   2. Trigger: S2 { demode var x: Box = Box(); init(); init(this @ local!) { exclave { } } }; a: S2 @~local = S2() and b: S2 @local! = S2() @local!.
//   3. Assert: the run prints LMSPEC-G-02-PASS w1=1 w2=1.

class Box {
    var w: Int64 = 1
}

struct S2 {
    demode var x: Box = Box()
    init() { }
    init(this @ local!) { exclave { } }
}

main(): Int64 {
    let a: S2 @ ~local = S2()
    let b: S2 @ local! = S2() @ local!
    println("LMSPEC-G-02-PASS w1=${a.x.w} w2=${b.x.w}")
    0
}
