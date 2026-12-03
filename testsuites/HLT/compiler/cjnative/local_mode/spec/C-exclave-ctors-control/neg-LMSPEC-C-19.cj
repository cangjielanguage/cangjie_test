/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f  2>&1 | compare %f
// ASSERT: scan must be a supertype of the least upperbound of all initializer this mode

// neg-LMSPEC-C-19: A ~local finalizer on a class mixing ~local and local! constructors is rejected
// Intent: Pin that a finalizer's this mode must be a supertype of the least upper bound of all constructor instance modes — ~local is not above local!, so the declaration fails to compile; acceptance turns this case red.
// Steps:
//   1. Declare: class FE with init(this @ ~local), init(this @ local!) (exclave-forced), and ~init(this @ ~local).
//   2. Trigger: the class declaration itself, compiled.
//   3. Assert: compile must fail, scan "must be a supertype of the least upperbound of all initializer this mode".

class FE {
    init(this @ ~local) {}
    init(this @ local!, t: Int64) { exclave { println("fe-bang") } }
    ~init(this @ ~local) {}
}

main(): Int64 {
    let a: FE @~local = FE()
    let b: FE @local! = FE(1) @ local!
    0
}
