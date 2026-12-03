/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f  2>&1 | compare %f
// ASSERT: scan exclave must be used in function

// neg-LMSPEC-C-06: An exclave inside an unqualified lambda body is rejected
// Intent: Pin that an exclave inside a lambda associates with the lambda itself, and a lambda with no local! non-Copyable parameter and a non-modal result fails the qualification and is rejected; acceptance turns this case red.
// Steps:
//   1. Declare: inLambda(a: W @local!) holding l = { => exclave { println } } and calling l().
//   2. Trigger: the lambda body's exclave, compiled.
//   3. Assert: compile must fail, scan "exclave must be used in function".

class W {
    var n: Int64
    init(this @ ~local) { this.n = 0 }
    init(this @ local!) { exclave { this.n = 0 } }
}

func inLambda(a: W @local!): Unit {
    let l = { =>
        exclave {
            println("lambda-exclave")
        }
    }
    l()
}

main(): Int64 {
    let a: W @local! = W() @ local!
    inLambda(a)
    0
}
