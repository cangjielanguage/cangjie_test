/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f -o %output  2>&1 | compare %f
// ASSERT: scan unexpected modal type here

// neg-LMSPEC-E-30: A modal annotation on a catch-pattern type is rejected
// Intent: Catch-pattern types E1..En are exception (data) types and accept no mode annotation at that position, so `catch (e: Exception @ ~local)` must be rejected. A regression that silently accepts and strips the annotation turns this case red.
// Steps:
//   1. Declare: the data-type-only rule at the catch-pattern type position.
//   2. Trigger: try { throw Exception("boom") } catch (e: Exception @ ~local) { let _ = e.message }.
//   3. Assert: compile-time rejection anchored on `unexpected modal type here` (compile stage).

main(): Int64 {
    try {
        throw Exception("boom")
    } catch (e: Exception @ ~local) {
        let _ = e.message
    }
    return 0
}
