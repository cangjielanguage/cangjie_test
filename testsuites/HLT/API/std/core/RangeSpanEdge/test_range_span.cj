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

@Test
class TestRangeSpan {
    @TestCase
    func incAscMax(): Unit {
        var a = 0
        var lastA: Int64 = 0
        let ra = Range<Int64>(0x7FFF_FFFF_FFFF_FFFE, 0x7FFF_FFFF_FFFF_FFFF, 1, true, true, true)
        for (v in ra) {
            a += 1
            lastA = v
            if (a > 10) { break }
        }
        @Expect(a, 2)
        @Expect(lastA, 0x7FFF_FFFF_FFFF_FFFF)
    }

    @TestCase
    func incDescMin(): Unit {
        var b = 0
        var lastB: Int64 = 0
        let rb = Range<Int64>(-0x8000_0000_0000_0000 + 1, -0x8000_0000_0000_0000, -1, true, true, true)
        for (v in rb) {
            b += 1
            lastB = v
            if (b > 10) { break }
        }
        @Expect(b, 2)
        @Expect(lastB, -0x8000_0000_0000_0000)
    }

    @TestCase
    func halfDescMin(): Unit {
        var c = 0
        let rc = Range<Int64>(-0x8000_0000_0000_0000 + 1, -0x8000_0000_0000_0000, -1, true, true, false)
        for (_ in rc) {
            c += 1
            if (c > 10) { break }
        }
        @Expect(c, 1)
    }

    @TestCase
    func exhaustedNone(): Unit {
        let rd = Range<Int64>(0x7FFF_FFFF_FFFF_FFFE, 0x7FFF_FFFF_FFFF_FFFF, 1, true, true, true)
        let it = rd.iterator()
        var d = 0
        var exhausted = false
        while (d < 5) {
            match (it.next()) {
                case Some(v) => d += 1
                case None => exhausted = true; break
            }
        }
        @Expect(d, 2)
        @Expect(exhausted, true)
    }

    @TestCase
    func fullSpanLazy(): Unit {
        var e = 0
        let re = Range<Int64>(-0x8000_0000_0000_0000, 0x7FFF_FFFF_FFFF_FFFF, 1, true, true, false)
        let ite = re.iterator()
        var first: Int64 = 0
        while (let Some(v) <- ite.next()) {
            e += 1
            if (e == 1) { first = v }
            if (e >= 3) { break }
        }
        @Expect(e, 3)
        @Expect(first, -0x8000_0000_0000_0000)
    }

    @TestCase
    func giantStep(): Unit {
        var f = 0
        let rf = Range<Int64>(-0x8000_0000_0000_0000 + 1, 0, 0x4000_0000_0000_0000, true, true, false)
        for (_ in rf) {
            f += 1
            if (f > 10) { break }
        }
        @Expect(f, 2)
    }

    @TestCase
    func u64IncDesc0(): Unit {
        var g = 0
        var lastG: UInt64 = 0
        let rg = Range<UInt64>(1, 0, -1, true, true, true)
        for (v in rg) {
            g += 1
            lastG = v
            if (g > 10) { break }
        }
        @Expect(g, 2)
        @Expect(lastG, 0)
    }

    @TestCase
    func u64OddStep(): Unit {
        var h = 0
        let rh = Range<UInt64>(3, 0, -2, true, true, false)
        for (_ in rh) {
            h += 1
            if (h > 10) { break }
        }
        @Expect(h, 2)
    }

    @TestCase
    func stepZeroIAE(): Unit {
        @Expect(probeRange(0, 5, z0()).startsWith("IAE"), true)
        @Expect(probeRange(5, 0, z0()).startsWith("IAE"), true)
    }

    @TestCase
    func emptyDomains(): Unit {
        var j1 = 0
        let rj1 = Range<Int64>(5, 3, 1, true, true, false)
        for (_ in rj1) {
            j1 += 1
            if (j1 > 10) { break }
        }
        var j2 = 0
        let rj2 = Range<Int64>(3, 5, -1, true, true, false)
        for (_ in rj2) {
            j2 += 1
            if (j2 > 10) { break }
        }
        @Expect(j1, 0)
        @Expect(j2, 0)
    }

    @TestCase
    func descMinStep3(): Unit {
        var k = 0
        let rk = Range<Int64>(-0x8000_0000_0000_0000 + 10, -0x8000_0000_0000_0000, -3, true, true, false)
        for (_ in rk) {
            k += 1
            if (k > 10) { break }
        }
        @Expect(k, 4)
    }

    @TestCase
    func i8DescMin(): Unit {
        var l = 0
        let rl = Range<Int8>(-126, -128, -3, true, true, false)
        for (_ in rl) {
            l += 1
            if (l > 10) { break }
        }
        @Expect(l, 1)
    }

    @TestCase
    func ascMaxStep3(): Unit {
        var m = 0
        let rm = Range<Int64>(0x7FFF_FFFF_FFFF_FFFF - 10, 0x7FFF_FFFF_FFFF_FFFF, 3, true, true, false)
        for (_ in rm) {
            m += 1
            if (m > 10) { break }
        }
        @Expect(m, 4)
    }
}

func z0(): Int64 { 0 }

func probeRange(start: Int64, end: Int64, step: Int64): String {
    try {
        let _ = Range<Int64>(start, end, step, true, true, false)
        return "NO-THROW"
    } catch (e: IllegalArgumentException) {
        return "IAE ${e.message}"
    }
}
