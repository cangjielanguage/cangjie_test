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
// ASSERT: scan PASS-E-03

// TC-LMSPEC-E-03: An @local! tuple or array literal accepts all-internal elements
// Intent: When a tuple or array literal is annotated @local!, every element must be internal; freshly created internal @local! class values satisfy the rule and the containers stay readable. A regression that rejects the all-internal literal or loses element access turns this case red.
// Steps:
//   1. Declare: the all-internal element rule for @local! tuple/array literals; the body sums element fields.
//   2. Trigger: x: C @local! = C() @local!; bind t: (C, C) @local! = (x, C() @local!) and a: Array<C> @local! = [C() @local!, C() @local!]; s = t[0].v + t[1].v + a[0].v + a[1].v.
//   3. Assert: the run prints PASS-E-03 exactly when s == 28.

class C {
    var v: Int64
    init(this @ ~local) { v = 1 }
    init(this @ local!) { exclave { v = 7 } }
}

main(): Int64 {
    let x: C @ local! = C() @ local!
    let t: (C, C) @ local! = (x, C() @ local!)
    let a: Array<C> @ local! = [C() @ local!, C() @ local!]
    let s = t[0].v + t[1].v + a[0].v + a[1].v
    if (s == 28) {
        println("PASS-E-03")
    } else {
        println("BAD-E-03")
    }
    return 0
}
