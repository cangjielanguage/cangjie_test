/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f -o %output  2>&1 | compare %f
// ASSERT: scan cannot capture @local? variable

// neg-LMSPEC-E-11: A @~local nested function cannot capture a @local? non-Copyable variable
// Intent: A nested function declared @ ~local has a ~local function object, which may not capture a non-Copyable @local? local variable; the capture must be rejected. A regression that accepts the capture turns this case red.
// Steps:
//   1. Declare: the capture rule for ~local nested functions against a @local? non-Copyable variable.
//   2. Trigger: probe() declares q: C @local? = C(), then @ ~local func f2(): Int64 { return q.v }, and calls f2().
//   3. Assert: compile-time rejection anchored on `cannot capture @local? variable` (compile stage).

class C {
    var v: Int64
    init(this @ ~local) { v = 1 }
    init(this @ local!) { exclave { v = 7 } }
}

func probe(): Int64 {
    let q: C @ local? = C()
    @ ~local func f2(): Int64 { return q.v }
    return f2()
}

main(): Int64 {
    return probe()
}
