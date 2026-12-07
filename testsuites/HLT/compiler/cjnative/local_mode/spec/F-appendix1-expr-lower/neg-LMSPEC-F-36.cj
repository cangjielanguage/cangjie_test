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

// neg-LMSPEC-F-36: Range sugar with @local! non-Copyable elements is rejected by the desugared rule
// Intent: The sugar c1..c2 desugars to a Range construction call, so with internal @local! elements the constructor-call rule requires the mismatched-types rejection, same as the explicit form. A regression that exempts the sugar spelling from the modal check turns this case red.
// Steps:
//   1. Declare: range-sugar desugaring into the constructor-call rule over modal elements.
//   2. Trigger: C <: Comparable<C> & Countable<C> with ~local and @local! constructors; c1 = C(1) @local!; c2 = C(3) @local!; r = c1..c2.
//   3. Assert: compile-time rejection anchored on `expected 'Class-C', found 'Class-C @local!'` (compile stage).

class C <: Comparable<C> & Countable<C> {
    var v: Int64 = 0
    init(this @ ~local, x: Int64) { this.v = x }
    init(this @ local!, x: Int64) { exclave { this.v = x } }
    public func compare(that: C): Ordering { if (this.v < that.v) { Ordering.LT } else if (this.v > that.v) { Ordering.GT } else { Ordering.EQ } }
    public func next(right: Int64): C { C(this.v + right) }
    public func position(): Int64 { v }
}
main(): Int64 {
    let c1 = C(1) @local!
    let c2 = C(3) @local!
    let r = c1..c2
    println("RANGE_OK")
    0
}

