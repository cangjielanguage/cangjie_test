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
// ASSERT: scan LMSPEC-G-16-PASS w1=1 w2=1

// TC-LMSPEC-G-16: Class members take a demode initializer and a single-mode @local! constructor initializer
// Intent: A demode-modified class member may carry a ~local initialization expression alongside mixed-mode constructors, and a non-Copyable class member may carry an initializer when all constructors are @local!. A regression in either initializer rule turns this case red.
// Steps:
//   1. Declare: the demode and single-mode initializer rules for class members; the body reads both members.
//   2. Trigger: C16a { demode var x: Box = Box(); init(); init(this @ local!) { exclave { } } }; C16b { var x: Box = Box(); init(this @ local!) { exclave { } } }; both instantiated as @local!.
//   3. Assert: the run prints LMSPEC-G-16-PASS w1=1 w2=1.

class Box {
    var w: Int64 = 1
    init(this @ local!) { exclave { } }
    init(this @ ~local) {}
}

class C16a {
    demode var x: Box = Box()
    init() { }
    init(this @ local!) { exclave { } }
}

class C16b {
    var x = Box()
    init(this @ local!) { exclave { } }
}

main(): Int64 {
    let a: C16a @ local! = C16a() @ local!
    let b: C16b @ local! = C16b() @ local!
    println("LMSPEC-G-16-PASS w1=${a.x.w} w2=${b.x.w}")
    0
}
