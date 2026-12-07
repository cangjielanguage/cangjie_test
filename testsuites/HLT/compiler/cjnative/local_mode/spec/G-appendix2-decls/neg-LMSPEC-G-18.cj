/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f -o %output  2>&1 | compare %f
// ASSERT: scan call to 'super' must be first expression in constructor

// neg-LMSPEC-G-18: super() not first in a local? class constructor's exclave is rejected
// Intent: A super(...) call must be the first expression in the mandatory exclave body; placing an assignment before super() must be rejected. A regression that accepts a delayed super call turns this case red.
// Steps:
//   1. Declare: the first-expression rule for super(...) in a constructor exclave.
//   2. Trigger: open class B { init() { } }; class D <: B { var v: Int64 = 0; init(this @ local?) { exclave { v = 5; super() } } }; main body empty.
//   3. Assert: compile-time rejection anchored on `call to 'super' must be first expression in constructor` (compile stage).

open class B {
    init() { }
}
class D <: B {
    var v: Int64 = 0
    init(this @ local?) {
        exclave {
            v = 5
            super()
        }
    }
}
main(): Int64 { 0 }
