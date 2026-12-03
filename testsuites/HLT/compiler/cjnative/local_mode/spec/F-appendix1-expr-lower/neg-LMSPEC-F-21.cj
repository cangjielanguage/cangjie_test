/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f -o %output  2>&1 | compare %f
// ASSERT: scan invalid subscript operator [] on type 'Class-K @local!'

// neg-LMSPEC-F-21: An index operator with default this @~local is unreachable from a @local! receiver
// Intent: operator func [] without a this specifier is this @~local; a @local! receiver is not a submode, so k[1] must be rejected. A regression that routes the local! receiver to the ~local operator turns this case red.
// Steps:
//   1. Declare: default-this operator reachability against a @local! receiver.
//   2. Trigger: K declares operator func [](idx: Int64): Int64 (no this specifier); f(k: K @local!) returns k[1]; main body empty.
//   3. Assert: compile-time rejection anchored on `invalid subscript operator [] on type 'Class-K @local!'` (compile stage).

class K {
    let n: Int64
    init(this @ ~local, n: Int64) { this.n = n }
    operator func [](idx: Int64): Int64 { return this.n + idx }
}
func f(k: K @local!): Int64 {
    return k[1]
}
main(): Int64 { 0 }

