/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f -o %output  2>&1 | compare %f
// ASSERT: scan cannot use exclave expression in spawn expr

// neg-LMSPEC-E-45: An exclave placed directly in a spawn body is rejected
// Intent: A spawn body evaluates in a new thread with no caller region to associate with, so an exclave expression placed directly in the body must be rejected. A regression that accepts the direct-form body exclave turns this case red.
// Steps:
//   1. Declare: the exclave ban over spawn bodies (direct form).
//   2. Trigger: let fut = spawn { exclave { 42 } }.
//   3. Assert: compile-time rejection anchored on `cannot use exclave expression in spawn expr` (compile stage).

class C {
    var v: Int64
    init(this @ ~local) { v = 1 }
    init(this @ local!) { exclave { v = 7 } }
}

main(): Int64 {
    let fut = spawn { exclave { 42 } }
    return fut.get()
}
