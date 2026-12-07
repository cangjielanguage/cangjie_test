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
// ASSERT: scan PASS-E-12

// TC-LMSPEC-E-12: if condition and if-let binding accept arbitrary modes
// Intent: An if condition may be a Bool of any mode (here an external @local! parameter) and an if-let binding over a @local? Option yields a @local? binding usable as such. A regression that restricts the condition mode or mis-binds the if-let pattern turns this case red.
// Steps:
//   1. Declare: if-condition mode freedom and the if-let binding-pattern rule; the body accumulates both results.
//   2. Trigger: probeExt(bExt: Bool @ local!) picks n+1 for true (expect 1); main binds opt: ?C @local? = Some(C()) and runs if (let Some(c) <- opt) { let q: C @local? = c; s += q.v } (expect s=1).
//   3. Assert: the run prints PASS-E-12 exactly when r1 == 1 and s == 1.

class C {
    var v: Int64
    init(this @ ~local) { v = 1 }
    init(this @ local!) { exclave { v = 7 } }
}

func probeExt(bExt: Bool @ local!): Int64 {
    var n: Int64 = 0
    if (bExt) { n = n + 1 } else { n = n + 10 }
    return n
}

main(): Int64 {
    let r1 = probeExt(true)
    let opt: ?C @ local? = Some(C())
    var s: Int64 = 0
    if (let Some(c) <- opt) {
        let q: C @ local? = c
        s = s + q.v
    }
    if (r1 == 1 && s == 1) {
        println("PASS-E-12")
    } else {
        println("BAD-E-12")
    }
    return 0
}
