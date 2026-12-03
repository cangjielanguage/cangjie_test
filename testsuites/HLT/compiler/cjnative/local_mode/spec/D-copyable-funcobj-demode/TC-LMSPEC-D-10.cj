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
// ASSERT: scan PASS_D10_NESTED_TILDELOCAL

// TC-LMSPEC-D-10: An explicit @ ~local descriptor before the func keyword parses and runs
// Intent: Pin that @ ~local func f1(): Int64 @ ~local is a legal nested-function spelling whose capture of a ~local variable and call both work; rejection turns the case red.
// Steps:
//   1. Declare: f1 with the explicit descriptor capturing y: KC @ ~local; assertion by the call result.
//   2. Trigger: f1() inside f.
//   3. Assert: scan PASS_D10_NESTED_TILDELOCAL — r==1.

class KC {
    let id: Int64
    init(this @ ~local) { this.id = 1 }
    init(this @ local!) { exclave { this.id = 2 } }
}

func f(): Int64 {
    let y: KC @ ~local = KC()
    @ ~local func f1(): Int64 @ ~local { y.id }   // explicit descriptor before the func keyword
    return f1()
}

main(): Int64 {
    let r = f()
    if (r == 1) {
        println("PASS_D10_NESTED_TILDELOCAL")
    } else {
        println("FAIL_D10 r=${r}")
    }
    0
}

/* SCAN
PASS_D10_NESTED_TILDELOCAL
*/
