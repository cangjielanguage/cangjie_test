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
// ASSERT: scan PASS_D12_DEMODE_LOCALBANG

// TC-LMSPEC-D-12: A demode member variable does not inherit the instance mode — it is always T @ ~local
// Intent: Pin that on a local! instance, a demode field reads as KC @ ~local and accepts a ~local right-hand side, while an ordinary field inherits the instance's local! mode; rejection of either face or a wrong value turns the case red.
// Steps:
//   1. Declare: class A with demode var globalField and var localField, initialized in the local! ctor; assertion by binding both reads to annotated slots.
//   2. Trigger: a.globalField = GLOBAL, w: KC @ ~local = a.globalField, lw: KC @ local! = a.localField.
//   3. Assert: scan PASS_D12_DEMODE_LOCALBANG; scan "1 2"; sum r must be 3 else FAIL_D12 prints.

class KC {
    let id: Int64
    init(this @ ~local) { this.id = 1 }
    init(this @ local!) { exclave { this.id = 2 } }
}

let GLOBAL: KC @ ~local = KC()

class A {
    demode var globalField: KC
    var localField: KC
    init(this @ local!) {
        exclave {
            this.globalField = GLOBAL
            this.localField = KC() @ local!
        }
    }
}

func f(): Int64 {
    let a: A @ local! = A() @ local!
    a.globalField = GLOBAL                  // demode field is always ~local: the write is legal
    let w: KC @ ~local = a.globalField      // read type is KC @ ~local
    let lw: KC @ local! = a.localField      // non-demode field inherits the instance's local! mode
    println("PASS_D12_DEMODE_LOCALBANG")
    println("${w.id} ${lw.id}")
    return w.id + lw.id
}

main(): Int64 {
    let r = f()
    if (r != 3) { println("FAIL_D12 r=${r}") }
    0
}

/* SCAN
PASS_D12_DEMODE_LOCALBANG
1 2
*/
