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
// ASSERT: scan PASS-C05-A
// ASSERT: scan PASS-C05-B
// ASSERT: scan-not FAIL

// TC-LMSPEC-C-05: The exclave func sugar compiles and behaves like an explicit exclave body
// Intent: Pin that declaring a function as exclave func is accepted and behaves as a body that is exactly one exclave block — an external local! parameter is internalized (side effects on it land), and the block's tail local! value is the return; the sugar rejected or semantically split turns the case red.
// Steps:
//   1. Declare: exclave func sugared(a: K2 @local!, t: Int64 @local!): K2 @local! bumping a and tail-returning a fresh K2(100); assertion by both effects.
//   2. Trigger: sugared(a, t) with a: K2 @local! = K2(2) and t = 5.
//   3. Assert: scan PASS-C05-A and PASS-C05-B; scan-not FAIL — sg.v==100 and a.v==7 (2 plus bump 5).

class K2 {
    var v: Int64
    init(this @ ~local, t: Int64) { this.v = t }
    init(this @ local!, t: Int64) { exclave { this.v = t } }
    func bump(this @ local!, d: Int64 @local!): Unit { v = v + d }
}

exclave func sugared(a: K2 @local!, t: Int64 @local!): K2 @local! {
    let r: K2 @local! = K2(100) @ local!
    a.bump(t)
    r
}

main(): Int64 {
    let a: K2 @local! = K2(2) @ local!
    let t: Int64 @local! = 5
    let sg: K2 @local! = sugared(a, t)
    if (sg.v == 100) {
        println("PASS-C05-A")
    } else {
        println("FAIL-C05-A sg.v=${sg.v}")
        return 1
    }
    if (a.v == 7) {
        println("PASS-C05-B")
        return 0
    }
    println("FAIL-C05-B a.v=${a.v}")
    return 1
}
