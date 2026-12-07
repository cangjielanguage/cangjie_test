/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f -o %output  2>&1 | compare %f
// ASSERT: scan found 'Class-C @local?'

// neg-LMSPEC-E-14: An if value shaped by an external branch is rejected at an @local! slot
// Intent: With an external branch tail the whole if expression is @local?; @local? is not a submode of @local!, so binding the if value to an @local! slot must be rejected. A regression that reports @local! for the whole if or accepts the binding turns this case red.
// Steps:
//   1. Declare: whole-if @local? typing against an @local! slot.
//   2. Trigger: probe(p: C @ local!) computes r = if (argsFlag()) { p } else { C() } and binds q: C @local! = r.
//   3. Assert: compile-time rejection anchored on `found 'Class-C @local?'` (compile stage).

class C {
    var v: Int64
    init(this @ ~local) { v = 1 }
    init(this @ local!) { exclave { v = 7 } }
}

func probe(p: C @ local!): Int64 {
    let flag = argsFlag()
    let r = if (flag) { p } else { C() }
    let q: C @ local! = r
    return q.v
}

main(): Int64 {
    return probe(C() @ local!)
}

func argsFlag(): Bool {
    return true
}
