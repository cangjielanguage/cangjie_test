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
// ASSERT: scan PASS_D11_NESTED_LOCALQ

// TC-LMSPEC-D-11: A @ local? nested function captures a local? alias of a local! value
// Intent: Pin that @ local? func f3 may capture z: KC @ local? (the local? alias of a local! value) and return a ~local value; rejection turns the case red.
// Steps:
//   1. Declare: x: KC @ local!, z: KC @ local? = x, @ local? func f3(): Int64 @ ~local referencing z; assertion by the call result.
//   2. Trigger: f3() inside f.
//   3. Assert: scan PASS_D11_NESTED_LOCALQ — r==42.

class KC {
    let id: Int64
    init(this @ ~local, n: Int64) { this.id = n }
    init(this @ local!, n: Int64) { exclave { this.id = n } }
}

func f(): Int64 {
    let x: KC @ local! = KC(1) @ local!
    let z: KC @ local? = x          // local? alias of a local! value: legal submode
    @ local? func f3(): Int64 @ ~local {
        let _ = z                    // captures z: KC @ local? — allowed
        42
    }
    return f3()
}

main(): Int64 {
    let r = f()
    if (r == 42) {
        println("PASS_D11_NESTED_LOCALQ")
    } else {
        println("FAIL_D11 r=${r}")
    }
    0
}

/* SCAN
PASS_D11_NESTED_LOCALQ
*/
