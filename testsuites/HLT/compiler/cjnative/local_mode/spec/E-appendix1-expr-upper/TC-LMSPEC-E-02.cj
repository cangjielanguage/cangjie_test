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
// ASSERT: scan PASS-E-02

// TC-LMSPEC-E-02: A tuple literal synthesizes LUB(internal @local!, ~local) = @local?
// Intent: A tuple literal whose elements mix an internal @local! value and a ~local value synthesizes the mode @local? by least upper bound, and the tuple binds to an @local? slot. A regression that infers the tuple as @local! or @~local breaks the @local? binding and turns this case red.
// Steps:
//   1. Declare: tuple-literal LUB synthesis; the body checks both element values after the @local? binding.
//   2. Trigger: x: C @local! = C() @local! (v=7); t = (x, C()) with the second element ~local (v=1); bind q: (C, C) @local? = t.
//   3. Assert: the run prints PASS-E-02 exactly when q[0].v == 7 and q[1].v == 1.

class C {
    var v: Int64
    init(this @ ~local) { v = 1 }
    init(this @ local!) { exclave { v = 7 } }
}

main(): Int64 {
    let x: C @ local! = C() @ local!
    let t = (x, C())
    let q: (C, C) @ local? = t
    if (q[0].v == 7 && q[1].v == 1) {
        println("PASS-E-02")
    } else {
        println("BAD-E-02")
    }
    return 0
}
