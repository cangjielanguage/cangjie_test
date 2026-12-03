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

// neg-LMSPEC-C-03: An exclave body referencing an outer non-Copyable local? local variable is rejected
// Intent: Pin that the exclave reference ban covers local? mode as well for non-Copyable types — a class-typed q: W @local? read inside the block fails to compile; silent acceptance turns this case red.
// Steps:
//   1. Declare: questOuter(a: W @local!) holding q: W @local? = W() declared before the exclave.
//   2. Trigger: a.name = q.name inside the exclave body.
//   3. Assert: compile must fail, scan "defined outside exclave".

class W {
    var name: String
    init(this @ ~local) { this.name = "" }
    init(this @ local!, s: String @local!) { exclave { this.name = s } }
}

func questOuter(a: W @local!): Unit {
    let q: W @local? = W()
    exclave {
        a.name = q.name
    }
}

main(): Int64 {
    let a: W @local! = W("a") @ local!
    questOuter(a)
    0
}
