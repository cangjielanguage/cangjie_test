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
// ASSERT: scan PASS-C16-A
// ASSERT: scan PASS-C16-B
// ASSERT: scan-not FAIL

// TC-LMSPEC-C-16: A local? finalizer covers a class mixing ~local and local! constructors
// Intent: Pin that when constructor modes are ~local and local!, their supertype is local?, so ~init(this @ local?) compiles and both instances construct normally (finalizer execution itself is not observable; the case pins compile acceptance and run health); rejection turns the case red.
// Steps:
//   1. Declare: class FD with init(this @ ~local), init(this @ local!) (exclave-forced), and ~init(this @ local?).
//   2. Trigger: FD() and FD(1) @ local! constructions.
//   3. Assert: scan PASS-C16-A and PASS-C16-B; scan-not FAIL.

class FD {
    init(this @ ~local) {}
    init(this @ local!, t: Int64) { exclave { println("fd-bang") } }
    ~init(this @ local?) {}
}

main(): Int64 {
    let a: FD @~local = FD()
    println("PASS-C16-A")
    let b: FD @local! = FD(1) @ local!
    println("PASS-C16-B")
    return 0
}
