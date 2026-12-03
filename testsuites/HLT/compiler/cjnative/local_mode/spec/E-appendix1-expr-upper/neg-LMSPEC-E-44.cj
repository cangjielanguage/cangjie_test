/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f -o %output  2>&1 | compare %f
// ASSERT: scan cannot return expression of internal @local!

// neg-LMSPEC-E-44: A spawn body returning a non-Copyable internal @local! value is rejected
// Intent: The spawn body's return type mode must be ~local, so a body whose value is a non-Copyable internal @local! C must be rejected. A regression that accepts the internal @local! body value turns this case red.
// Steps:
//   1. Declare: the ~local-only return mode of spawn bodies.
//   2. Trigger: mk(): C @local! { exclave { C() @ local! } }; let fut = spawn { mk() }.
//   3. Assert: compile-time rejection anchored on `cannot return expression of internal @local!` (compile stage).

class C {
    var v: Int64
    init(this @ ~local) { v = 1 }
    init(this @ local!) { exclave { v = 7 } }
}

func mk(): C @ local! { exclave { C() @ local! } }

main(): Int64 {
    let fut = spawn { mk() }
    return 0
}
