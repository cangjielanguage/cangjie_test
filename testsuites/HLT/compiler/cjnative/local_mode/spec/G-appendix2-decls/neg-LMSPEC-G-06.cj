/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f -o %output  2>&1 | compare %f
// ASSERT: scan no matching function declaration for function call 'this'

// neg-LMSPEC-G-06: A struct constructor delegation across this modes is rejected
// Intent: this(...) in a constructor body requires the called constructor to have the same this mode specifier; delegating from init(this @ local!) to the ~local constructor must be rejected. A regression that accepts the cross-mode delegation turns this case red.
// Steps:
//   1. Declare: the same-this-mode rule for constructor delegation via this(...).
//   2. Trigger: struct S { init(this @ ~local, n: Int64) { v = n }; init(this @ local!) { exclave { this(7) } } }; main body empty.
//   3. Assert: compile-time rejection anchored on `no matching function declaration for function call 'this'` (compile stage).

struct S {
    var v: Int64 = 0
    init(this @ ~local, n: Int64) { v = n }
    init(this @ local!) { exclave { this(7) } }
}
main(): Int64 { 0 }
