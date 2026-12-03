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
// ASSERT: scan PASS-E-08

// TC-LMSPEC-E-08: A @local! parameter is internal inside an exclave block
// Intent: Within an exclave block the otherwise external @local! parameter is internal: it passes to an @local! parameter, binds to an @local? slot, and its fields read normally. A regression that keeps the parameter external inside exclave turns this case red.
// Steps:
//   1. Declare: exclave internalization of @local! parameters; the body observes all three uses.
//   2. Trigger: probe(p: C @ local!) runs exclave { r = sink(p) (expect 7); q: C @local? = p; return r + q.v }; main calls probe(C() @ local!).
//   3. Assert: the run prints PASS-E-08 exactly when the returned sum == 14.

class C {
    var v: Int64
    init(this @ ~local) { v = 1 }
    init(this @ local!) { exclave { v = 7 } }
}

func sink(c: C @ local!): Int64 { return c.v }

func probe(p: C @ local!): Int64 {
    exclave {
        let r = sink(p)
        let q: C @ local? = p
        return r + q.v
    }
}

main(): Int64 {
    let r = probe(C() @ local!)
    if (r == 14) {
        println("PASS-E-08")
    } else {
        println("BAD-E-08")
    }
    return 0
}
