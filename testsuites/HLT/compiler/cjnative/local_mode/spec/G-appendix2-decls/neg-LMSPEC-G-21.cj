/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f -o %output  2>&1 | compare %f
// ASSERT: scan cannot use exclave expression in static init

// neg-LMSPEC-G-21: An exclave in a class static init body is rejected
// Intent: The body of a class static init cannot be associated with any exclave expressions, so static init() { exclave { } } must be rejected. A regression that accepts the static-init exclave turns this case red.
// Steps:
//   1. Declare: the exclave ban over class static init bodies.
//   2. Trigger: class C { static init() { exclave { } } }; main body empty.
//   3. Assert: compile-time rejection anchored on `cannot use exclave expression in static init` (compile stage).

class C {
    static init() { exclave { } }
}
main(): Int64 { 0 }
