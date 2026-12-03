/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f -o %output  2>&1 | compare %f
// ASSERT: scan no matching function declaration for function call

// neg-LMSPEC-G-16: A class @local? receiver cannot call a this @local! member
// Intent: Class member accessibility follows the submode rule: @local? is not a submode of @local!, so c.localOnly() on a @local? receiver must be rejected. A regression that widens accessibility turns this case red.
// Steps:
//   1. Declare: submode reachability against a this @local! class method from a @local? receiver.
//   2. Trigger: class C { func localOnly(this @ local!): Int64 { 2 } }; c: C @ local? = C(); r = c.localOnly().
//   3. Assert: compile-time rejection anchored on `no matching function declaration for function call` (compile stage).

class C {
    func localOnly(this @ local!): Int64 { 2 }
}
main(): Int64 {
    let c: C @ local? = C()
    let r = c.localOnly()
    println("bad")
    0
}
