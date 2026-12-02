/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f  2>&1 | compare %f
// ASSERT: scan cannot assign internal @local! expression to expression of

// neg-LMSPEC-C-07: Outside exclave, an internal local! right-hand side assigned to an external left-hand side is rejected
// Intent: Pin that the internal-to-external assignment ban holds without the exclave wrapper — a.name = newName with newName declared in the function body fails to compile, which is exactly what the exclave form exists to permit; acceptance turns this case red.
// Steps:
//   1. Declare: modifyOut(a: P @local!) holding newName: String @local! = "Junior" declared in the body.
//   2. Trigger: a.name = newName directly in the body (no exclave).
//   3. Assert: compile must fail, scan "cannot assign internal @local! expression to expression of".

class P {
    var name: String
    var age: Int64
    init(this @ ~local) { this.name = ""; this.age = 0 }
    init(this @ local!) { exclave { this.name = ""; this.age = 0 } }
}

func modifyOut(a: P @local!): Unit {
    let newName: String @local! = "Junior"
    a.name = newName
}

main(): Int64 {
    let p: P @local! = P() @ local!
    modifyOut(p)
    0
}
