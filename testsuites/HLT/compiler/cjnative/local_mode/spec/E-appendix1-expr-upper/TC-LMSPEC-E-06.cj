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
// ASSERT: scan PASS-E-06

// TC-LMSPEC-E-06: An internal @local! variable passes to an @local! parameter and binds to an @local? slot
// Intent: A local variable declared with an initializer C() @local! is internal, so it satisfies the call rule for a sink(c: C @local!) parameter and also binds to an @local? slot by the submode rule. A regression that treats the variable as external or blocks the @local? binding turns this case red.
// Steps:
//   1. Declare: variable-expression mode = declared type mode with internal-ness of @local! locals; the body checks both observations.
//   2. Trigger: x: C @local! = C() @local!; call sink(x) returning x.v (expect 7); bind q: C @local? = x and read q.v (expect 7).
//   3. Assert: the run prints PASS-E-06 exactly when r1 == 7 and q.v == 7.

class C {
    var v: Int64
    init(this @ ~local) { v = 1 }
    init(this @ local!) { exclave { v = 7 } }
}

func sink(c: C @ local!): Int64 { return c.v }

main(): Int64 {
    let x: C @ local! = C() @ local!
    let r1 = sink(x)
    let q: C @ local? = x
    if (r1 == 7 && q.v == 7) {
        println("PASS-E-06")
    } else {
        println("BAD-E-06")
    }
    return 0
}
