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

// neg-LMSPEC-E-15: A match value shaped by an external branch is rejected at an @local! slot
// Intent: One external branch tail makes the whole match value @local?; binding it to an @local! slot must be rejected. A regression that mis-types the whole match or accepts the binding turns this case red.
// Steps:
//   1. Declare: whole-match @local? typing against an @local! slot.
//   2. Trigger: probe(p: C @ local!, b: Bool) computes r = match (b) { case true => p; case false => C() } and binds q: C @local! = r; main calls probe(C() @ local!, true).
//   3. Assert: compile-time rejection anchored on `found 'Class-C @local?'` (compile stage).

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
    let q: C @ local! = r
    return q.v
}

main(): Int64 {
    return probe(C() @ local!, true)
}
