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
// ASSERT: scan PASS_D15_DEMODE_INITIALIZER

// TC-LMSPEC-D-15: A demode member's initializer must be ~local even when the class has other-mode constructors
// Intent: Pin that demode let g: KC = GLOBAL (~local initializer) and unlabeled demode var n = 42 (Copyable primitive initializer) both compile in a class that also has a local! constructor, with values readable from a local! instance; rejection or a wrong value turns the case red.
// Steps:
//   1. Declare: class A with demode let g = GLOBAL, demode var n = 42, var l set by the local! ctor; assertion by summing reads from the instance.
//   2. Trigger: a: A @ local! = A() @ local!, s = a.g.id + a.n + a.l.id.
//   3. Assert: scan PASS_D15_DEMODE_INITIALIZER — s==52 (9+42+1).

class KC {
    let id: Int64
    init(this @ ~local, n: Int64) { this.id = n }
    init(this @ local!, n: Int64) { exclave { this.id = n } }
}

let GLOBAL: KC @ ~local = KC(9)

class A {
    demode let g: KC = GLOBAL    // initializer must be ~local: GLOBAL is
    demode var n = 42            // unlabeled demode var with a Copyable primitive initializer
    var l: KC
    init(this @ local!) { exclave { this.l = KC(1) @ local! } }
}

main(): Int64 {
    let a: A @ local! = A() @ local!
    let s: Int64 = a.g.id + a.n + a.l.id
    if (s == 52) {
        println("PASS_D15_DEMODE_INITIALIZER")
    } else {
        println("FAIL_D15 s=${s}")
    }
    0
}

/* SCAN
PASS_D15_DEMODE_INITIALIZER
*/
