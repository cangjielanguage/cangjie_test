/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f -o %output  2>&1 | compare %f
// ASSERT: scan mismatched types

// neg-LMSPEC-F-40: Coalescing ?? cannot smuggle an external payload into an @local! parameter
// Intent: The sugar p ?? d desugars to a match whose Some binding degrades an external selector to @local?, so the coalesced result must fail the @local! parameter call rule with mismatched types, same as the desugared form. A regression that lets the external payload through the sugar turns this case red.
// Steps:
//   1. Declare: coalescing desugaring with binding degradation against the @local! call rule.
//   2. Trigger: f(p: ?NC @local!, d: NC @local!) returns sink(p ?? d) with sink(x: NC @local!); main body empty.
//   3. Assert: compile-time rejection anchored on `mismatched types` (compile stage).

class NC {
    var v: Int64 = 0
    init(this @ local!) { exclave { } }
}
func sink(x: NC @local!): Int64 {
    return x.v
}
func f(p: ?NC @local!, d: NC @local!): Int64 {
    return sink(p ?? d)
}
main(): Int64 {
    println("COAL")
    0
}

