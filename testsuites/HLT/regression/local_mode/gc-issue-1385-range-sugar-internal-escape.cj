/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f 2>&1 | compare %f
// ASSERT: scan mismatched types

// gc-issue-1385-range-sugar-internal-escape: Range sugar keeps the internal @local! escape check
// Intent: Building c1..c2 from internal @local! instances and returning it from escape(): Range<C> must be rejected, exactly like the explicit Range<C>(c1, c2, 1, true, false, false) construction: the sugar must not bypass the @local! argument escape check. The sugared form compiling turns this case red (the unguarded flow then crashes on the dangling range).
// Steps:
//   1. Declare: class C <: Comparable<C> & Countable<C> with a @~local and a @local! constructor; escape() builds c1 = C(1) @local! and c2 = C(10) @local! and returns c1..c2.
//   2. Trigger: main iterates the returned range printing i.v.
//   3. Assert: compile-time rejection anchored on the mismatched-types diagnostic; the explicit Range<C>(...) spelling of the same construction is rejected with the same diagnostic, so the sugar must not be quieter.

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
    let c2 = C(10) @local!
    // the explicit constructor spelling is caught, the c1..c2 sugar must be caught the same way
    let r = c1..c2
    return r
}
main(): Int64 {
    let r = escape()
    for (i in r) {
        println(i.v)
    }
    0
}
