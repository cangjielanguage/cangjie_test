/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f -o %output  2>&1 | compare %f
// ASSERT: scan finalizer cannot have any parameter

// neg-LMSPEC-G-23: A finalizer with a normal parameter is rejected
// Intent: The this mode specifier must be the first and only element of the finalizer's parameter list; ~init(this @ local?, x: Int64) must be rejected. A regression that accepts finalizer parameters turns this case red.
// Steps:
//   1. Declare: the no-parameter rule for finalizers.
//   2. Trigger: class C { init() { }; ~init(this @ local?, x: Int64) { } }; main body empty.
//   3. Assert: compile-time rejection anchored on `finalizer cannot have any parameter` (compile stage).

class C {
    init() { }
    ~init(this @ local?, x: Int64) { }
}
main(): Int64 { 0 }
