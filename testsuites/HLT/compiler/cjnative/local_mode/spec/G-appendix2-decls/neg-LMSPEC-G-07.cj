/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f -o %output  2>&1 | compare %f
// ASSERT: scan no matching constructor for call

// neg-LMSPEC-G-07: Explicit @~local instantiation is rejected when only an @local! constructor exists
// Intent: The eligible constructor candidates are those whose this mode specifier is identical to the instance mode specifier, so S() @ ~local with only init(this @ local!) must be rejected. A regression that loosens the identical-candidate gate on the explicit spelling turns this case red.
// Steps:
//   1. Declare: the identical-candidate gate on the explicit instance mode spelling.
//   2. Trigger: struct S { var v: Int64 = 0; init(this @ local!) { exclave { } } }; let s = S() @ ~local.
//   3. Assert: compile-time rejection anchored on `no matching constructor for call` (compile stage).

struct S {
    var v: Int64 = 0
    init(this @ local!) { exclave { } }
}
main(): Int64 {
    let s = S() @ ~local
    0
}
