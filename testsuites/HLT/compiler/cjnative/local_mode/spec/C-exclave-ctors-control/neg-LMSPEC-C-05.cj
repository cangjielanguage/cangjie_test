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

// neg-LMSPEC-C-05: An exclave inside a nested local function without qualification is rejected
// Intent: Pin that an exclave associates with the innermost enclosing function body — a nested local function inner(): Unit with no local! non-Copyable parameter and a non-modal return type fails the qualification, so its exclave is rejected; acceptance turns this case red.
// Steps:
//   1. Declare: outer(a: W @local!) declaring local func inner(): Unit whose body is an exclave, called after declaration.
//   2. Trigger: inner() — the qualification check fires at compile time.
//   3. Assert: compile must fail, scan "exclave must be used in function".

class W {
    var n: Int64
    init(this @ ~local) { this.n = 0 }
    init(this @ local!) { exclave { this.n = 0 } }
}

func outer(a: W @local!): Unit {
    func inner(): Unit {
        exclave {
            println("nested-func-exclave")
        }
    }
    inner()
}

main(): Int64 {
    let a: W @local! = W() @ local!
    outer(a)
    0
}
