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

// neg-LMSPEC-G-30: An enum ~local receiver cannot call a this @local! member
// Intent: Enum member accessibility follows the submode rule; a @~local receiver is not a submode of @local!, so e.localOnly() must be rejected. A regression that widens accessibility turns this case red.
// Steps:
//   1. Declare: submode reachability against a this @local! enum method from a ~local receiver.
//   2. Trigger: enum E { A | B; func localOnly(this @ local!): Int64 { 2 } }; e: E @ ~local = E.A; r = e.localOnly().
//   3. Assert: compile-time rejection anchored on `no matching function declaration for function call` (compile stage).

enum E {
    A | B
    func localOnly(this @ local!): Int64 { 2 }
}
main(): Int64 {
    let e: E @ ~local = E.A
    let r = e.localOnly()
    println("bad")
    0
}
