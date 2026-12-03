/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f -o %output  2>&1 | compare %f
// ASSERT: scan cannot pass argument of external @local!

// neg-LMSPEC-E-21: A for-in element bound from an external @local! array parameter is rejected at an @local! slot
// Intent: The for loop variable matches the iterable by the binding-pattern rule, so elements of an external @local! array parameter degrade to @local?; passing the element to sink(c: C @local!) must be rejected. A regression that binds the element as internal @local! and lets it sink turns this case red.
// Steps:
//   1. Declare: for-in element binding degradation against the @local! call rule.
//   2. Trigger: probe(arr: Array<C> @ local!) runs for (c in arr) { s += sink(c) }; main builds arr: Array<C> @local! = [C() @local!, C() @local!] and calls probe(arr).
//   3. Assert: compile-time rejection anchored on `cannot pass argument of external @local!` (compile stage).
// Note: latest nightly enforces the ban via the external @local! argument rule (sema_external_local_arg) instead of the local? binding-degradation face pinned here on fork; rejection polarity unchanged.

class C {
    var v: Int64
    init(this @ ~local) { v = 1 }
    init(this @ local!) { exclave { v = 7 } }
}

func sink(c: C @ local!): Int64 { return c.v }

func probe(arr: Array<C> @ local!): Int64 {
    var s: Int64 = 0
    for (c in arr) {
        s = s + sink(c)
    }
    return s
}

main(): Int64 {
    let arr: Array<C> @ local! = [C() @ local!, C() @ local!]
    return probe(arr)
}
