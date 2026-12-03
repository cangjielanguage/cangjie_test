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
// ASSERT: scan LMSPEC-G-03-PASS w=1

// TC-LMSPEC-G-03: Single-mode @local! constructors admit a non-Copyable member initializer
// Intent: When all constructors of the struct generate instances of one mode m (here only init(this @ local!)), a non-Copyable member may carry an initialization expression of that mode. A regression that rejects the initializer under a single-mode constructor set turns this case red.
// Steps:
//   1. Declare: the single-mode constructor initializer rule for non-Copyable members.
//   2. Trigger: S3 { var x: Box = Box(); init(this @ local!) { exclave { } } }; a: S3 @ local! = S3() @ local!.
//   3. Assert: the run prints LMSPEC-G-03-PASS w=1.

class Box {
    var w: Int64 = 1
    init(this @ local!) { exclave { } }
}

struct S3 {
    var x: Box = Box()
    init(this @ local!) { exclave { } }
}

main(): Int64 {
    let a: S3 @ local! = S3() @ local!
    println("LMSPEC-G-03-PASS w=${a.x.w}")
    0
}
