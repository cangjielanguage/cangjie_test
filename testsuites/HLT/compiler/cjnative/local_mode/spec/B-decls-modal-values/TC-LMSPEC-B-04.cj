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
// ASSERT: scan LMSPEC-B-04-PASS

// TC-LMSPEC-B-04: Instance member mode follows the instance — one declaration, three instance modes
// Intent: Pin that the same member x read from a local! instance, a ~local instance, and a local? alias yields values typed local!, ~local, and local? respectively, each binding to the matching modal slot; rejection of any leg turns the case red.
// Steps:
//   1. Declare: class C with dual-mode ctors; assertion by binding each member read to its explicitly annotated slot.
//   2. Trigger: c1: C @ local! = C(11) then r1: Int64 @ local! = c1.x; c2: C @ ~local then r2: Int64 @ ~local = c2.x; c3: C @ local? = c1 then r3: Int64 @ local? = c3.x.
//   3. Assert: scan LMSPEC-B-04-PASS — r1==11, r2==0, r3==11.

class C {
    var x: Int64 = 0
    init() { }
    init(this @ local!, s: Int64) { exclave { x = s } }
}

main(): Int64 {
    let c1: C @ local! = C(11)
    let r1: Int64 @ local! = c1.x
    let c2: C @ ~local = C()
    let r2: Int64 @ ~local = c2.x
    let c3: C @ local? = c1
    let r3: Int64 @ local? = c3.x
    println("LMSPEC-B-04-PASS ${r1} ${r2} ${r3}")
    0
}
