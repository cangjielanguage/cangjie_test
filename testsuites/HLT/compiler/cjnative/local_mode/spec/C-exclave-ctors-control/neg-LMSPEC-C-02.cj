/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f  2>&1 | compare %f
// ASSERT: scan defined outside exclave

// neg-LMSPEC-C-02: An exclave body referencing an outer non-Copyable local! local variable is rejected
// Intent: Pin that the exclave block cannot refer to an outer local! variable of non-Copyable type — the associated region has already ended and the reference would dangle — so a class-typed s: W @local! read inside the block fails to compile; silent acceptance turns this case red.
// Steps:
//   1. Declare: modifyLocal(a: W @local!) holding s: W @local! = W("x") @ local! declared before the exclave.
//   2. Trigger: a.name = s.name inside the exclave body.
//   3. Assert: compile must fail, scan "defined outside exclave".

class W {
    var name: String
    init(this @ ~local) { this.name = "" }
    init(this @ local!, s: String @local!) { exclave { this.name = s } }
}

func modifyLocal(a: W @local!): Unit {
    let s: W @local! = W("x") @ local!
    exclave {
        a.name = s.name
    }
}

main(): Int64 {
    let a: W @local! = W("a") @ local!
    modifyLocal(a)
    0
}
