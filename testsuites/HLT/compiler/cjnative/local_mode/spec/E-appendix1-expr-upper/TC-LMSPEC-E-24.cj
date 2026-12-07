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
// ASSERT: scan PASS-E-24

// TC-LMSPEC-E-24: An external try-body tail makes the whole try value @local?
// Intent: When the try body tail is an external @local! parameter, the whole try value is @local? and binds to an @local? slot. A regression that keeps the try value internal turns this case red.
// Steps:
//   1. Declare: external-arm try typing; the body binds the try value to an @local? slot inside a @local!-parameter function.
//   2. Trigger: probe(p: C @ local!) computes r = try { p } catch (_: Exception) { C() }, binds q: C @local? = r and returns q.v; main calls probe(C() @ local!).
//   3. Assert: the run prints PASS-E-24 exactly when the returned value >= 1.

class C {
    var v: Int64
    init(this @ ~local) { v = 1 }
    init(this @ local!) { exclave { v = 7 } }
}

func probe(p: C @ local!): Int64 {
    let r = try { p } catch (_: Exception) { C() }
    let q: C @ local? = r
    return q.v
}

main(): Int64 {
    let r = probe(C() @ local!)
    if (r >= 1) {
        println("PASS-E-24")
    } else {
        println("BAD-E-24")
    }
    return 0
}
