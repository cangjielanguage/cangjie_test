/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f  2>&1 | compare %f
// ASSERT: scan cannot use exclave expression in finalizer

// neg-LMSPEC-C-20: An exclave expression inside a finalizer body is rejected
// Intent: Pin that a finalizer cannot be associated with any exclave expression — even when the this-mode supertype rule is satisfied — so an exclave inside ~init fails to compile; acceptance turns this case red.
// Steps:
//   1. Declare: class FF with ~local and local! ctors and ~init(this @ local?) containing exclave { println }.
//   2. Trigger: the finalizer declaration itself, compiled.
//   3. Assert: compile must fail, scan "cannot use exclave expression in finalizer".

class FF {
    init(this @ ~local) {}
    init(this @ local!, t: Int64) { exclave { println("ff-bang") } }
    ~init(this @ local?) {
        exclave {
            println("ff-fin")
        }
    }
}

main(): Int64 {
    let a: FF @~local = FF()
    0
}
