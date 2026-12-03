/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f -o %output  2>&1 | compare %f
// ASSERT: scan expected 'Class-KC @local!'

// neg-LMSPEC-D-12: Assigning a ~local right-hand side to a non-demode field of a local! instance is rejected
// Intent: Pin that a field without demode inherits the instance's mode — a.localField is KC @ local! — so assigning the ~local GLOBAL fails to compile; acceptance turns this case red.
// Steps:
//   1. Declare: class A with var localField set by the local! ctor, f(a: A @ local!) assigning a.localField = GLOBAL.
//   2. Trigger: the assignment inside f, compiled.
//   3. Assert: compile must fail, scan "expected 'Class-KC @local!'".

class KC {
    let id: Int64
    init(this @ ~local) { this.id = 1 }
    init(this @ local!) { exclave { this.id = 2 } }
}

let GLOBAL: KC @ ~local = KC()

class A {
    var localField: KC
    init(this @ local!) { exclave { this.localField = KC() @ local! } }
}

func f(a: A @ local!): Int64 {
    a.localField = GLOBAL   // ERROR: localField inherits KC @ local!
    a.localField.id
}

main(): Int64 { 0 }
