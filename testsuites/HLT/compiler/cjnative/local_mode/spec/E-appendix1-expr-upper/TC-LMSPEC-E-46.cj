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
// ASSERT: scan PASS-E-46

// TC-LMSPEC-E-46: synchronized works in statement and value form with modal body statements
// Intent: synchronized(m){body} is sugar for try/finally typed by the desugared form: the statement form assigns, the value form yields the desugared try value, and modal statements are legal in the body. A regression in any form turns this case red.
// Steps:
//   1. Declare: synchronized statement/value forms with a Mutex receiver; the body exercises both and a @local? statement.
//   2. Trigger: lk = Mutex(); synchronized(lk) { n = 42 }; r = synchronized(lk) { n + 1 } (expect 43); c: C @local? = C(); synchronized(lk) { s = c.v } (expect 1).
//   3. Assert: the run prints PASS-E-46 exactly when r == 43 and s == 1.

import std.sync.*

class C {
    var v: Int64
    init(this @ ~local) { v = 1 }
    init(this @ local!) { exclave { v = 7 } }
}

main(): Int64 {
    let lk = Mutex()
    var n: Int64 = 0
    synchronized(lk) { n = 42 }
    let r = synchronized(lk) { n + 1 }
    let c: C @ local? = C()
    var s: Int64 = 0
    synchronized(lk) { s = c.v }
    if (r == 43 && s == 1) {
        println("PASS-E-46")
    } else {
        println("BAD-E-46")
    }
    return 0
}
