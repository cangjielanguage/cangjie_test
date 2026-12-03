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
// ASSERT: scan PASS-E-15

// TC-LMSPEC-E-15: A match value with an external branch tail reads as @local?
// Intent: The match selector may be of any mode, and when one branch tail expression is external the whole match value is @local? and binds to an @local? slot. A regression that mis-types the whole match turns this case red.
// Steps:
//   1. Declare: match selector mode freedom and whole-match LUB with an external arm; the body binds the match value to an @local? slot.
//   2. Trigger: probe(p: C @ local!, b: Bool) computes r = match (b) { case true => p; case false => C() }, binds q: C @local? = r and returns q.v; main calls probe(C() @ local!, true).
//   3. Assert: the run prints PASS-E-15 exactly when the returned value >= 1.

class C {
    var v: Int64
    init(this @ ~local) { v = 1 }
    init(this @ local!) { exclave { v = 7 } }
}

func probe(p: C @ local!, b: Bool): Int64 {
    let r = match (b) {
        case true => p
        case false => C()
    }
    let q: C @ local? = r
    return q.v
}

main(): Int64 {
    let r = probe(C() @ local!, true)
    if (r >= 1) {
        println("PASS-E-15")
    } else {
        println("BAD-E-15")
    }
    return 0
}
