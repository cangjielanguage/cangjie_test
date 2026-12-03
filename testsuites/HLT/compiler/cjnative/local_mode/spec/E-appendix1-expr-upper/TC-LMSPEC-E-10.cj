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
// ASSERT: scan PASS-E-10

// TC-LMSPEC-E-10: A @local? nested function captures a @local? non-Copyable local variable
// Intent: A nested function declared @ local? carries the function-name mode equal to its declared mode and may capture a non-Copyable @local? local variable. A regression that rejects the capture or mis-spells the mode qualifier turns this case red.
// Steps:
//   1. Declare: nested-function mode qualifier and capture rule; the body returns the captured value.
//   2. Trigger: probe() declares q: C @local? = C() (v=1), then @ local? func f1(): Int64 { return q.v }, and returns f1() (expect 1).
//   3. Assert: the run prints PASS-E-10 exactly when the returned value == 1.

class C {
    var v: Int64
    init(this @ ~local) { v = 1 }
    init(this @ local!) { exclave { v = 7 } }
}

func probe(): Int64 {
    let q: C @ local? = C()
    @ local? func f1(): Int64 { return q.v }
    return f1()
}

main(): Int64 {
    let r = probe()
    if (r == 1) {
        println("PASS-E-10")
    } else {
        println("BAD-E-10")
    }
    return 0
}
