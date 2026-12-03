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
// ASSERT: scan LMSPEC-G-09-PASS g1=2 g2=1

// TC-LMSPEC-G-09: An explicit instance mode specifier on struct instantiation fixes the instance mode
// Intent: An optional instance mode specifier after the argument list fixes the constructed instance's mode: G<Int64>() @ local! yields a @local! instance whose this @local! methods are callable, while G<Int64>() without a specifier is a ~local instance. A regression that ignores the specifier turns this case red.
// Steps:
//   1. Declare: instance mode specifier on struct instantiation; the body observes the mode through method reachability.
//   2. Trigger: G<T> declares init(), init(this @ local!) { exclave { } }, localOnly(this @ local!) = 1 and anyMode(this @ local?) = 2; g1: G<Int64> @ ~local = G<Int64>() calls anyMode() (expect 2); g2: G<Int64> @ local! = G<Int64>() @ local! calls localOnly() (expect 1).
//   3. Assert: the run prints LMSPEC-G-09-PASS g1=2 g2=1.

struct G<T> {
    init() { }
    init(this @ local!) { exclave { } }
    func localOnly(this @ local!): Int64 { 1 }
    func anyMode(this @ local?): Int64 { 2 }
}

main(): Int64 {
    let g1: G<Int64> @ ~local = G<Int64>()
    let g2: G<Int64> @ local! = G<Int64>() @ local!
    println("LMSPEC-G-09-PASS g1=${g1.anyMode()} g2=${g2.localOnly()}")
    0
}
