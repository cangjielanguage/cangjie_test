/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 * 
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 1
// EXEC: %compiler %cmp_opt %f -o %output %cmp_utest_opt
// RUN-EXEC: %run %run_opt %output %run_utest_opt %run_args

import std.unittest.*
import std.unittest.testmacro.*

func propRange(r: Range<Int64>): (Int64, Int64, Int64) {
    var n = 0
    var first = 0
    for (v in r) { n += 1; if (n == 1) { first = v }; if (n >= 3) { break } }
    return (r.start, r.step, n * 1000000 + first)
}

struct Tick <: Countable<Tick> & Comparable<Tick> {
    let v: Int64
    init(v: Int64) { this.v = v }
    public func next(right: Int64): Tick {
        return Tick(this.v + right)
    }
    public func position(): Int64 {
        return this.v
    }
    public func compare(that: Tick): Ordering {
        return this.v.compare(that.v)
    }
}

@Test
class TestRangePatho {
    @TestCase
    func copyIndependent(): Unit {
        let r1 = Range<Int64>(0, 10, 1, true, true, false)
        let r2 = r1
        var c1 = 0
        for (_ in r2) { c1 += 1; if (c1 >= 3) { break } }
        var c2 = 0
        for (_ in r1) { c2 += 1; if (c2 >= 3) { break } }
        @Expect(c1, 3)
        @Expect(c2, 3)
    }

    @TestCase
    func inArray(): Unit {
        let arr: Array<Range<Int64>> = [Range<Int64>(0, 3, 1, true, true, false), Range<Int64>(10, 13, 1, true, true, false)]
        var total = 0
        for (r in arr) { for (_ in r) { total += 1 } }
        @Expect(total, 6)
    }

    @TestCase
    func propagate(): Unit {
        let pr = propRange(Range<Int64>(100, 200, 7, true, true, false))
        @Expect(pr[0], 100)
        @Expect(pr[1], 7)
        @Expect(pr[2], 3000100)
    }

    @TestCase
    func valueEquality(): Unit {
        let r1 = Range<Int64>(0, 10, 1, true, true, false)
        @Expect(r1 == Range<Int64>(0, 10, 1, true, true, false), true)
        @Expect(r1 == Range<Int64>(0, 10, 2, true, true, false), false)
    }

    @TestCase
    func optHugeLazy(): Unit {
        let opt = Some(Range<Int64>(-0x8000_0000_0000_0000, 0x7FFF_FFFF_FFFF_FFFF, 1, true, true, false))
        var n = 0
        match (opt) {
            case Some(r) =>
                for (_ in r) {
                    n += 1
                    if (n >= 3) { break }
                }
            case None => ()
        }
        @Expect(n, 3)
    }

    @TestCase
    func negStep(): Unit {
        let neg = propRange(Range<Int64>(30, 20, -3, true, true, false))
        @Expect(neg[0], 30)
        @Expect(neg[1], -3)
        @Expect(neg[2], 3000030)
    }

    @TestCase
    func i8Range(): Unit {
        let r8 = Range<Int8>(-126, -128, -1, true, true, false)
        var c8 = 0
        for (_ in r8) { c8 += 1; if (c8 > 10) { break } }
        @Expect(c8, 2)
    }

    @TestCase
    func tickRange(): Unit {
        let tickR = Range<Tick>(Tick(0), Tick(5), 1, true, true, false)
        var tc = 0
        for (_ in tickR) { tc += 1; if (tc > 10) { break } }
        @Expect(tc, 5)
    }
}
