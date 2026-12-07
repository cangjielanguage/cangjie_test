/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f -o %output  2>&1 | compare %f
// ASSERT: scan cannot access local variable

// neg-LMSPEC-E-43: A spawn body calling a @local? nested function by name is rejected
// Intent: A function-name expression carries its declared mode, and a @local? nested function object is non-Copyable and @local?, so naming foo() inside a spawn body must be rejected. A regression that drops the named-reference arm of the capture ban turns this case red.
// Steps:
//   1. Declare: the spawn capture ban over named references to @local? nested functions.
//   2. Trigger: probe() declares q: C @local? = C(), @ local? func foo(): Int64 { return q.v }, builds fut = spawn { foo() } and returns fut.get(); main calls probe().
//   3. Assert: compile-time rejection anchored on `cannot access local variable` (compile stage).

class C {
    var v: Int64
    init(this @ ~local) { v = 1 }
    init(this @ local!) { exclave { v = 7 } }
}

func probe(): Int64 {
    let q: C @ local? = C()
    @ local? func foo(): Int64 { return q.v }
    let fut = spawn { foo() }
    return fut.get()
}

main(): Int64 {
    return probe()
}
