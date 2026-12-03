/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f -o %output  2>&1 | compare %f
// ASSERT: scan cannot use exclave expression in finalizer

// neg-LMSPEC-G-25: An exclave in a finalizer body is rejected
// Intent: A finalizer cannot be associated with any exclave expression, so ~init() { exclave { } } must be rejected. A regression that accepts the finalizer exclave turns this case red.
// Steps:
//   1. Declare: the exclave ban over finalizer bodies.
//   2. Trigger: class C { init() { }; ~init() { exclave { } } }; main body empty.
//   3. Assert: compile-time rejection anchored on `cannot use exclave expression in finalizer` (compile stage).

class C {
    init() { }
    ~init() { exclave { } }
}
main(): Int64 { 0 }
