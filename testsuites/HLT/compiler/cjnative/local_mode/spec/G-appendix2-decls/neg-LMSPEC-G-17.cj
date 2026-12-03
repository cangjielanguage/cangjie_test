/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f -o %output  2>&1 | compare %f
// ASSERT: scan whole body of @local! constructor must be in exclave

// neg-LMSPEC-G-17: A class @local! constructor body must start with a mandatory exclave
// Intent: A class constructor declared this @ local! must start its body with a mandatory exclave expression; a plain assignment body must be rejected. A regression that accepts an exclave-free local! constructor turns this case red.
// Steps:
//   1. Declare: the mandatory-exclave rule for local! class constructors.
//   2. Trigger: class C { var v: Int64 = 0; init(this @ local!) { v = 1 } }; main body empty.
//   3. Assert: compile-time rejection anchored on `whole body of @local! constructor must be in exclave` (compile stage).

class C {
    var v: Int64 = 0
    init(this @ local!) { v = 1 }
}
main(): Int64 { 0 }
