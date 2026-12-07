/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f -o %output  2>&1 | compare %f
// ASSERT: scan must be a supertype of the least upperbound

// neg-LMSPEC-G-24: A ~local finalizer over a mixed-mode constructor set is rejected
// Intent: The finalizer's this mode must be a supermode of all instance mode specifiers across the object's constructors; @~local is not a supermode of {@~local, @local!}, so the combination must be rejected. A regression that loosens the supermode rule turns this case red.
// Steps:
//   1. Declare: the finalizer this-mode supermode rule against a {@~local, @local!} constructor set.
//   2. Trigger: class C { init() { }; init(this @ local!) { exclave { } }; ~init() { } }; main body empty.
//   3. Assert: compile-time rejection anchored on `must be a supertype of the least upperbound` (compile stage).

class C {
    init() { }
    init(this @ local!) { exclave { } }
    ~init() { }
}
main(): Int64 { 0 }
