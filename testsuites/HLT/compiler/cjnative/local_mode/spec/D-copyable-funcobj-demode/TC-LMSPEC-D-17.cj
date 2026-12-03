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
// ASSERT: scan PASS_D17_EXCLAVE_FINALLY

// TC-LMSPEC-D-17: The exclave-in-try ban covers try and catch bodies but not finally
// Intent: Pin that the ban on exclave expressions around try statements names the try body and catch body only, so an exclave inside finally compiles and runs in order with the try body; rejection of the finally form turns the case red.
// Steps:
//   1. Declare: f(p: KC @ local!) with try { println } finally { exclave { println } } (the local! parameter gives the exclave valid association); assertion by output order.
//   2. Trigger: f(KC(1) @ local!).
//   3. Assert: scan "body-ran", "finally-exclave-ran", PASS_D17_EXCLAVE_FINALLY.

class KC {
    let id: Int64
    init(this @ ~local, n: Int64) { this.id = n }
    init(this @ local!, n: Int64) { exclave { this.id = n } }
}

func f(p: KC @ local!): Unit {
    try {
        println("body-ran")
    } finally {
        exclave { println("finally-exclave-ran") }   // the exclave ban covers try and catch bodies, not finally
    }
}

main(): Int64 {
    f(KC(1) @ local!)
    println("PASS_D17_EXCLAVE_FINALLY")
    0
}

/* SCAN
body-ran
finally-exclave-ran
PASS_D17_EXCLAVE_FINALLY
*/
