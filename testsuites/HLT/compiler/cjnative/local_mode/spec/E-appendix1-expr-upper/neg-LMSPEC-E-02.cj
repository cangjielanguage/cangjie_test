/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f -o %output  2>&1 | compare %f
// ASSERT: scan found 'Tuple<Class-C, Class-C> @local?'

// neg-LMSPEC-E-02: An LUB-synthesized @local? tuple is rejected at an @local! slot
// Intent: A tuple literal mixing an internal @local! element and a ~local element synthesizes @local? by LUB; @local? is not a submode of @local!, so binding the tuple to an @local! slot must be rejected. A regression that accepts the binding or reports a different found mode turns this case red.
// Steps:
//   1. Declare: tuple-literal LUB synthesis against the @local! slot submode rule.
//   2. Trigger: x: C @local! = C() @local!; t = (x, C()); let bad: (C, C) @local! = t.
//   3. Assert: compile-time rejection anchored on the diagnostic `found 'Tuple<Class-C, Class-C> @local?'` (compile stage).

class C {
    var v: Int64
    init(this @ ~local) { v = 1 }
    init(this @ local!) { exclave { v = 7 } }
}

main(): Int64 {
    let x: C @ local! = C() @ local!
    let t = (x, C())
    let bad: (C, C) @ local! = t
    return 0
}
