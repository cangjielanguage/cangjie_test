/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f -o %output  2>&1 | compare %f
// ASSERT: scan expected 'Interface-I @local!', found 'Interface-I @local?'

// neg-LMSPEC-F-32: An as-unwrapped value from an external operand is rejected at an @local! parameter
// Intent: For an external @local! operand, k as I yields Option<I> @local?; the unwrapped Some binding is @local? and passing it to takeI(i: I @local!) must be rejected by the submode rule. A regression that keeps the as result @local! for external operands turns this case red.
// Steps:
//   1. Declare: as-result degradation for an external operand against the @local! call rule.
//   2. Trigger: f(k: K @local!) computes o = k as I and matches case Some(i) => r = takeI(i) with takeI(i: I @local!); main body empty.
//   3. Assert: compile-time rejection anchored on `expected 'Interface-I @local!', found 'Interface-I @local?'` (compile stage).

interface I { }
class K <: I {
    let v: Int64
    init(this @ local!, x: Int64) { exclave { v = x } }
}
func takeI(i: I @local!): Int64 { return 1 }
func f(k: K @local!): Int64 {
    let o = k as I
    var r: Int64 = 0
    match (o) {
        case Some(i) => r = takeI(i)
        case None => r = 0
    }
    return r
}
main(): Int64 { 0 }

