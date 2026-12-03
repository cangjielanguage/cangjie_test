/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f -o %output  2>&1 | compare %f
// ASSERT: scan no matching function declaration for function call 'super'

// neg-LMSPEC-G-19: A local? class constructor delegating to a ~local base constructor is rejected
// Intent: The super-called constructor must have the same this mode specifier as the current constructor; super() from a this @local? constructor to the ~local base init must be rejected. A regression that accepts the cross-mode super delegation turns this case red.
// Steps:
//   1. Declare: the same-this-mode rule for super(...) delegation.
//   2. Trigger: open class B { init() { } }; class D <: B { init(this @ local?) { exclave { super() } } }; main body empty.
//   3. Assert: compile-time rejection anchored on `no matching function declaration for function call 'super'` (compile stage).

open class B {
    init() { }
}
class D <: B {
    init(this @ local?) {
        exclave {
            super()
        }
    }
}
main(): Int64 { 0 }
