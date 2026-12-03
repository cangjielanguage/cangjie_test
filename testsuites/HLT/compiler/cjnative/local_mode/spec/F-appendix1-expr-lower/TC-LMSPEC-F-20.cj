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
// ASSERT: scan PASS-F-20

// TC-LMSPEC-F-20: The index operator e1[e2] follows the declared this mode reachability
// Intent: e1[e2] resolves through operator func [] with the this-mode reachability rule: a this @local? operator is reachable from @local? receivers and ~local receivers (submode), a this @local! operator from @local! receivers. A regression in any receiver-declaration combination turns this case red.
// Steps:
//   1. Declare: index-operator this-mode reachability; the body indexes three receiver combinations and compares values.
//   2. Trigger: K1 declares operator func [](this @local?, idx: Int64): a: K1 @local? = K1(1), a[2] (expect 3); b = K1(3) (~local), b[4] (expect 7); K2 declares operator func [](this @local!, idx: Int64): c = K2(5) @local!, c[6] (expect 5 + 6*10 = 65).
//   3. Assert: the run prints PASS-F-20 with r1=3 r2=7 r3=65.

class K1 {
    let n: Int64
    init(this @ ~local, n: Int64) { this.n = n }
    operator func [](this @local?, idx: Int64): Int64 { return this.n + idx }
}
class K2 {
    let n: Int64
    init(this @ local!, n: Int64) { exclave { this.n = n } }
    operator func [](this @local!, idx: Int64): Int64 { return this.n + idx * 10 }
}
main(): Int64 {
    let a: K1 @local? = K1(1)
    let r1 = a[2]
    let b = K1(3)
    let r2 = b[4]
    let c = K2(5) @local!
    let r3 = c[6]
    println("PASS-F-20 ${r1} ${r2} ${r3}")
    0
}

