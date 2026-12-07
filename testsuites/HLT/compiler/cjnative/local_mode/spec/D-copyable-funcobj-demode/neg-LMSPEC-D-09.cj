/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f -o %output  2>&1 | compare %f
// ASSERT: scan cannot capture @local! variable

// neg-LMSPEC-D-09: A nested function (descriptor omitted, so @ ~local) capturing a local! variable is rejected
// Intent: Pin that the omitted descriptor means @ ~local, whose capture set excludes local! variables — a nested function over x: KC @ local! fails to compile; acceptance turns this case red.
// Steps:
//   1. Declare: f() holding x: KC @ local! and func f2(): Int64 @ ~local referencing x.
//   2. Trigger: the capture inside f2, compiled.
//   3. Assert: compile must fail, scan "cannot capture @local! variable".

class KC {
    let id: Int64
    init(this @ ~local) { this.id = 1 }
    init(this @ local!) { exclave { this.id = 2 } }
}

func f(): Int64 {
    let x: KC @ local! = KC() @ local!
    func f2(): Int64 @ ~local {
        let _ = x   // ERROR: nested function (equivalent to @ ~local) captures local! x
        1
    }
    return f2()
}

main(): Int64 { 0 }
