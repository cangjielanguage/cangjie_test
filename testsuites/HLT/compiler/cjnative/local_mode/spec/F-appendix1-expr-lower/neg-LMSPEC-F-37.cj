/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f -o %output  2>&1 | compare %f
// ASSERT: scan expected 'Class-C', found 'Class-C @local!'

// neg-LMSPEC-F-37: An explicit Range construction with @local! arguments is rejected
// Intent: The explicit form Range<C>(c1, c2, 1, true, false, false) goes through the constructor-call rule; @local! arguments at a ~local data-type parameter slot must be rejected. A regression that accepts the modal construction arguments turns this case red.
// Steps:
//   1. Declare: the constructor-call rule over an explicit Range construction with modal arguments.
//   2. Trigger: escape() builds c1 = C(1) @local!, c2 = C(2) @local! and r = Range<C>(c1, c2, 1, true, false, false), returning r.
//   3. Assert: compile-time rejection anchored on `expected 'Class-C', found 'Class-C @local!'` (compile stage).

class C <: Comparable<C> & Countable<C> {
    var v: Int64 = 0
    init(this @ ~local, x: Int64) { this.v = x }
    init(this @ local!, x: Int64) { exclave { this.v = x } }
    public func compare(that: C): Ordering { if (this.v < that.v) { Ordering.LT } else if (this.v > that.v) { Ordering.GT } else { Ordering.EQ } }
    public func next(right: Int64): C { C(this.v + right) }
    public func position(): Int64 { v }
}
func escape(): Range<C> {
    let c1 = C(1) @local!
    let c2 = C(2) @local!
    let r = Range<C>(c1, c2, 1, true, false, false)
    return r
}
main(): Int64 { 0 }

