/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f -o %output  2>&1 | compare %f
// ASSERT: scan unimplemented interface function

// neg-LMSPEC-G-26: Overriding an interface function with a different this mode is rejected
// Intent: When overriding an instance member function, the overriding function's this mode specifier must be the same as the overridden one; implementing a this @~local interface function as this @local? counts as unimplemented and must be rejected. A regression that accepts the mismatched override turns this case red.
// Steps:
//   1. Declare: the same-this-mode rule for interface function overrides.
//   2. Trigger: interface I { func f(this @ ~local, s: String @ local?): Unit }; class C <: I { public func f(this @ local?, s: String @ local?): Unit { } }; main body empty.
//   3. Assert: compile-time rejection anchored on `unimplemented interface function` (compile stage).

interface I {
    func f(this @ ~local, s: String @ local?): Unit
}
class C <: I {
    public func f(this @ local?, s: String @ local?): Unit { }
}
main(): Int64 { 0 }
