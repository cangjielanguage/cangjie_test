/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC: %compiler %cmp_opt --experimental --enable-local-mode %f -o %output
// RUN-EXEC-PIPE: %run %run_opt %output %run_args | compare %f
// ASSERT: scan LMSPEC-G-10-PASS ctx=1 default=1

// TC-LMSPEC-G-10: An omitted instance mode infers from context, defaulting to ~local
// Intent: Without an explicit instance mode specifier the mode infers from the context (an @local? annotation with a struct whose constructors can only make ~local instances works), and when the mode is not unambiguously inferable it defaults to ~local, picking the ~local constructor. A regression in either inference path turns this case red.
// Steps:
//   1. Declare: instance-mode inference and default; the body observes both paths.
//   2. Trigger: u: U @ local? = U() with U { init(); func anyMode(this @ local?) } calls anyMode() (expect 1); t = T() with T { init() { v = 1 }; init(this @ local!) { exclave { v = 2 } } } must pick the ~local constructor (t.v = 1).
//   3. Assert: the run prints LMSPEC-G-10-PASS ctx=1 default=1.

struct U {
    init() { }
    func anyMode(this @ local?): Int64 { 1 }
}

struct T {
    var v: Int64 = 0
    init() { v = 1 }
    init(this @ local!) { exclave { v = 2 } }
}

main(): Int64 {
    let u: U @ local? = U()
    let ctx = u.anyMode()
    let t = T()
    println("LMSPEC-G-10-PASS ctx=${ctx} default=${t.v}")
    0
}
