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
// ASSERT: scan PASS_D14_DEMODE_RECEIVERS

// TC-LMSPEC-D-14: The demode member rule holds on every receiver mode — read always ~local, write unrestricted by the receiver
// Intent: Pin that a demode field read yields T @ ~local from local!, local?, and ~local receivers alike (proven by explicit T @ ~local annotations), that a demode write through a local? receiver is legal, and that a non-demode field still inherits the instance mode; rejection of any face turns the case red.
// Steps:
//   1. Declare: class A with demode var globalField and var localField, dual ctors; assertion by annotated reads and the write calls.
//   2. Trigger: w1/w2/w3: KC @ ~local = <receiver>.globalField, a2.globalField = GLOBAL, a.globalField = GLOBAL, lw: KC @ local! = a.localField.
//   3. Assert: scan PASS_D14_DEMODE_RECEIVERS; sum r must be 8 else FAIL_D14 prints.

class KC {
    let id: Int64
    init(this @ ~local) { this.id = 1 }
    init(this @ local!) { exclave { this.id = 2 } }
}

let GLOBAL: KC @ ~local = KC()

class A {
    demode var globalField: KC
    var localField: KC
    init(this @ ~local) { this.globalField = GLOBAL; this.localField = KC() }
    init(this @ local!) { exclave { this.globalField = GLOBAL; this.localField = KC() @ local! } }
}

func f(): Int64 {
    let a: A @ local! = A() @ local!
    let a2: A @ local? = a
    let w1: KC @ ~local = a.globalField      // local! receiver: read type is always ~local
    let w2: KC @ ~local = a2.globalField     // local? receiver: still always ~local
    let a3: A @ ~local = A()
    let w3: KC @ ~local = a3.globalField     // ~local receiver
    a2.globalField = GLOBAL                  // demode write through a local? receiver: no receiver-mode restriction
    a.globalField = GLOBAL
    let lw: KC @ local! = a.localField       // non-demode field inherits local!
    let s: Int64 = a.localField.id + a3.localField.id
    println("PASS_D14_DEMODE_RECEIVERS")
    return w1.id + w2.id + w3.id + lw.id + s
}

main(): Int64 {
    let r = f()
    if (r != 8) { println("FAIL_D14 r=${r}") }
    0
}

/* SCAN
PASS_D14_DEMODE_RECEIVERS
*/
