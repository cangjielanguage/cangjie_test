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
// ASSERT: scan PASS-G09-A v=0
// ASSERT: scan-not FAIL

// neg-LMSPEC-G-09: A bare construction resolves the unique @local! constructor
// Intent: With init(this @ local!) as the only constructor, the bare spelling let s = S() has a single overload candidate and resolves to it — the construction is unambiguous, so it compiles and initializes. A compiler that rejects the unique-candidate bare construction turns this case red.
// Steps:
//   1. Declare: struct S with a single local! constructor; the binding reads the initialized field.
//   2. Trigger: let s = S(); read s.v.
//   3. Assert: RUN prints PASS-G09-A v=0.

struct S {
    var v: Int64 = 0
    init(this @ local!) { exclave { } }
}
main(): Int64 {
    let s = S()
    println("PASS-G09-A v=${s.v}")
    0
}
