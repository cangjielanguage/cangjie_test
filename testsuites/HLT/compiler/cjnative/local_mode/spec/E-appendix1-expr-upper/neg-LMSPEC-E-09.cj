/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f -o %output  2>&1 | compare %f
// ASSERT: scan expected data type here, got modal type

// neg-LMSPEC-E-09: A global variable declared with an @local! type is rejected
// Intent: Global variables are always ~local (regions exist only inside function bodies), so a top-level let with a modal type C @local! must be rejected at the data-type position. A regression that accepts modal global types turns this case red.
// Steps:
//   1. Declare: the ~local-only rule for global variable type positions.
//   2. Trigger: top-level `let g: C @ local! = C() @ local!` beside main.
//   3. Assert: compile-time rejection anchored on `expected data type here, got modal type` (compile stage).

class C {
    var v: Int64
    init(this @ ~local) { v = 1 }
    init(this @ local!) { exclave { v = 7 } }
}

let g: C @ local! = C() @ local!

main(): Int64 {
    return 0
}
