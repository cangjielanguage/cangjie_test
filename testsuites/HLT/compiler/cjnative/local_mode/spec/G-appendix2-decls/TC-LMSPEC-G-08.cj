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
// ASSERT: scan LMSPEC-G-08-PASS v=7

// TC-LMSPEC-G-08: A @local! struct constructor delegates via this(...) as the first exclave expression
// Intent: In a @local! struct constructor, this(...) calls another constructor with the same this mode specifier and must be the first expression in the mandatory exclave body; the delegated constructor's assignments take effect on the instance. A regression that rejects the same-mode delegation or loses the delegated assignments turns this case red.
// Steps:
//   1. Declare: constructor delegation via this(...) inside a mandatory exclave; the body reads the delegated field.
//   2. Trigger: S8 { init(this @ local!, n: Int64) { exclave { v = n } }; init(this @ local!) { exclave { this(7) } } }; a: S8 @ local! = S8() @ local!.
//   3. Assert: the run prints LMSPEC-G-08-PASS v=7.

struct S8 {
    var v: Int64 = 0
    init(this @ local!, n: Int64) { exclave { v = n } }
    init(this @ local!) { exclave { this(7) } }
}

main(): Int64 {
    let a: S8 @ local! = S8() @ local!
    println("LMSPEC-G-08-PASS v=${a.v}")
    0
}
