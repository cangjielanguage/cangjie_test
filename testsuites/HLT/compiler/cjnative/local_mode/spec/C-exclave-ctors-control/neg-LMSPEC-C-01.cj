/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f  2>&1 | compare %f
// ASSERT: scan exclave cannot be nested

// neg-LMSPEC-C-01: Nesting an exclave inside an exclave of the same function is rejected
// Intent: Pin that one function region cannot end twice — an exclave nested within an exclave body fails to compile; silent acceptance turns this case red.
// Steps:
//   1. Declare: nestedBody(a: W @local!) whose exclave body contains a second exclave.
//   2. Trigger: the nested form itself, compiled.
//   3. Assert: compile must fail, scan "exclave cannot be nested".

class W {
    var n: Int64
    init(this @ ~local) { this.n = 0 }
    init(this @ local!) { exclave { this.n = 0 } }
}

func nestedBody(a: W @local!): Unit {
    exclave {
        exclave {
            a.n = 1
        }
    }
}

main(): Int64 {
    let a: W @local! = W() @ local!
    nestedBody(a)
    0
}
