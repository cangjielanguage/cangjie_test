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
// ASSERT: scan PASS-G08-A v=0
// ASSERT: scan-not FAIL

// neg-LMSPEC-G-08: A @local? binding resolves the unique @local! constructor by submode
// Intent: With init(this @ local!) as the only constructor, the initializer expression for a @local? binding resolves that unique constructor — the created instance's local! mode is a submode of the demanded local? — so let s: S @ local? = S() compiles and initializes. A compiler that rejects the unique-candidate construction turns this case red.
// Steps:
//   1. Declare: struct S with a single local! constructor; the binding reads the initialized field.
//   2. Trigger: let s: S @ local? = S(); read s.v.
//   3. Assert: RUN prints PASS-G08-A v=0.

struct S {
    var v: Int64 = 0
    init(this @ local!) { exclave { } }
}
main(): Int64 {
    let s: S @ local? = S()
    println("PASS-G08-A v=${s.v}")
    0
}
