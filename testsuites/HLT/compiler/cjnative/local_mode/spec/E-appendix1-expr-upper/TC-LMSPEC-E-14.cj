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
// ASSERT: scan PASS-E-14

// TC-LMSPEC-E-14: An external branch tail makes the whole if value @local?
// Intent: When any branch tail expression is external (here a @local! parameter), the whole if expression is @local? and binds to an @local? slot. A regression that keeps the if internal @local! breaks the @local? binding and turns this case red.
// Steps:
//   1. Declare: external-branch if typing; the body binds the if value to an @local? slot inside a @local!-parameter function.
//   2. Trigger: probe(p: C @ local!) computes r = if (argsFlag()) { p } else { C() }, binds q: C @local? = r and returns q.v; main calls probe(C() @ local!).
//   3. Assert: the run prints PASS-E-14 exactly when the returned value >= 1.

class C {
    var v: Int64
    init(this @ ~local) { v = 1 }
    init(this @ local!) { exclave { v = 7 } }
}

func probe(p: C @ local!): Int64 {
    let flag = argsFlag()
    let r = if (flag) { p } else { C() }
    let q: C @ local? = r
    return q.v
}

main(): Int64 {
    let r = probe(C() @ local!)
    if (r >= 1) {
        println("PASS-E-14")
    } else {
        println("BAD-E-14")
    }
    return 0
}

func argsFlag(): Bool {
    return true
}
