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
// ASSERT: scan GC1304=9

// gc-issue-1304-const-modal-ctor-no-ice: const constructors with exclave bodies compile and const-fold
// A const init(this @ local!) with an exclave body and a const exclave init(this @ local?) are legal
// declarations, and const variables initialized from their instances fold without crashing, global or
// local. Failure signal: if const evaluation ICEs on the modal constructor again, the compile fails
// and this case turns red.
// Steps:
//   1. Declare: class D with member u = 9, const init(this @ local!) { exclave { } }, const exclave init(this @ local?) {} and const W/Z/Y built from instances of both modes.
//   2. Trigger: run the program, which prints the folded local const Y.
//   3. Assert: run prints GC1304=9; mapped to the ASSERT scan line.
class D {
    let u: Int64 = 9
    // the exclave expression used to ICE
    const init(this @ local!) { exclave { } }
    // the exclave modifier used to ICE as well
    // const exclave init(this @ local!) {}
    // independent of the this degree, local? used to ICE as well
    const exclave init(this @ local?) {}
}

// global consts used to ICE
const W: Int64 = (D() @ local!).u
const Z: Int64 = (D() @ local?).u

main(): Unit {
    // a local const used to ICE as well
    const Y: Int64 = (D() @ local!).u
    println("GC1304=${Y}")
}
