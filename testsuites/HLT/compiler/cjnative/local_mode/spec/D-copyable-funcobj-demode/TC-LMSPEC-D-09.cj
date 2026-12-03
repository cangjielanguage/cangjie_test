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
// ASSERT: scan PASS_D09_NESTED_OMITTED

// TC-LMSPEC-D-09: A nested function with the descriptor omitted is equivalent to @ ~local
// Intent: Pin that a nested function with no mode descriptor behaves as @ ~local and may capture a ~local variable, staying backward compatible; rejection or wrong value turns the case red.
// Steps:
//   1. Declare: inner(): Int64 @ ~local capturing y: KC @ ~local; assertion by the call result.
//   2. Trigger: inner() inside f.
//   3. Assert: scan PASS_D09_NESTED_OMITTED — r==1.

class KC {
    let id: Int64
    init(this @ ~local) { this.id = 1 }
    init(this @ local!) { exclave { this.id = 2 } }
}

func f(): Int64 {
    let y: KC @ ~local = KC()
    func inner(): Int64 @ ~local { y.id }   // omitted descriptor is equivalent to @ ~local
    return inner()
}

main(): Int64 {
    let r = f()
    if (r == 1) {
        println("PASS_D09_NESTED_OMITTED")
    } else {
        println("FAIL_D09 r=${r}")
    }
    0
}

/* SCAN
PASS_D09_NESTED_OMITTED
*/
