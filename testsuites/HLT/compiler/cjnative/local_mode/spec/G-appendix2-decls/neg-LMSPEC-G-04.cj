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

// neg-LMSPEC-G-04: A struct @local? receiver cannot call a this @local! member
// Intent: A member function is accessible from x only when the receiver's mode is a submode of the method's this mode; @local? is not a submode of @local!, so s.localOnly() must be rejected. A regression that widens accessibility turns this case red.
// Steps:
//   1. Declare: submode reachability against a this @local! method from a @local? receiver.
//   2. Trigger: struct S { func localOnly(this @ local!): Int64 { 2 } }; s: S @ local? = S(); r = s.localOnly().
//   3. Assert: compile-time rejection anchored on `no matching function declaration for function call` (compile stage).

struct S {
    func localOnly(this @ local!): Int64 { 2 }
}
main(): Int64 {
    let s: S @ local? = S()
    let r = s.localOnly()
    println("bad")
    0
}
