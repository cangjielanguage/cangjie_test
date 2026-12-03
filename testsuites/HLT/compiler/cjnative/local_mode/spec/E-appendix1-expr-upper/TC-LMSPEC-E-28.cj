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
// ASSERT: scan FINALLY-EXCLAVE-14
// ASSERT: scan PASS-E-28

// TC-LMSPEC-E-28: An exclave in the finally body of a try with a @local! parameter compiles and runs
// Intent: The exclave prohibition covers the try body (b1) and catch body (b2) only; the finally body (b3) is outside the prohibition, so an exclave associated with the enclosing function in the finally block compiles and executes. A regression that extends the ban to the finally body turns this case red.
// Steps:
//   1. Declare: the exclave-ban scope over try/catch/finally; the body runs a finally-block exclave and prints from inside it.
//   2. Trigger: probe(p: C @ local!) runs try { log += p.v } finally { exclave { println("FINALLY-EXCLAVE-${log + p.v}") } }; main calls probe(C() @ local!) and prints the pass marker.
//   3. Assert: the run prints FINALLY-EXCLAVE-14 (log=7 plus p.v=7) and PASS-E-28, matching the two ASSERT scans 1:1.

class C {
    var v: Int64
    init(this @ ~local) { v = 1 }
    init(this @ local!) { exclave { v = 7 } }
}

func probe(p: C @ local!): Unit {
    var log: Int64 = 0
    try {
        log = log + p.v
    } finally {
        exclave { println("FINALLY-EXCLAVE-${log + p.v}") }
    }
}

main(): Int64 {
    probe(C() @ local!)
    println("PASS-E-28")
    return 0
}
