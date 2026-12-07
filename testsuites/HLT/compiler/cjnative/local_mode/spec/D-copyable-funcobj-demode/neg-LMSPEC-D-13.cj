/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f -o %output  2>&1 | compare %f
// ASSERT: scan found 'Class-KC @local!'

// neg-LMSPEC-D-13: Assigning a local! right-hand side to a demode field is rejected
// Intent: Pin that a demode field's right-hand side must be T @ ~local — a.localField-style write with KC() @ local! fails to compile; acceptance turns this case red.
// Steps:
//   1. Declare: class A with demode var globalField, f() holding a: A @ local!.
//   2. Trigger: a.globalField = KC() @ local!.
//   3. Assert: compile must fail, scan "found 'Class-KC @local!'".

class KC {
    let id: Int64
    init(this @ ~local) { this.id = 1 }
    init(this @ local!) { exclave { this.id = 2 } }
}

let GLOBAL: KC @ ~local = KC()

class A {
    demode var globalField: KC
    init(this @ local!) { exclave { this.globalField = GLOBAL } }
}

func f(): Int64 {
    let a: A @ local! = A() @ local!
    a.globalField = KC() @ local!   // a demode field requires a ~local right-hand side
    a.globalField.id
}

main(): Int64 { 0 }
