/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// Regression for issue 2828 (AUDIT-978): Int*/UInt*.format shared fmtInteger
// parsed an uncapped precision and built zero padding via repeated String.+
// concatenation - O(N^2) copying with no upper bound let a single
// Int64.format(".<n>") call pin a CPU and exhaust memory (CWE-400). Fix adds
// MAX_INTEGER_PRECISION (100000) and a single-pass O(N) construction.
// EXEC: %compiler %cmp_opt %f -o %n.%suffix %cmp_utest_opt
// EXEC: %run %run_opt %n.%suffix %run_utest_opt

import std.convert.*
import std.unittest.*
import std.core.*
import std.unittest.testmacro.*

@Test
public class Test_IntegerFormatPrecisionCap {
    // Cap: precision beyond MAX_INTEGER_PRECISION throws (aligns with the
    // existing width / float-precision caps' error wording).
    @TestCase
    func testPrecisionCapThrows(): Unit {
        try {
            let _ = Int64(1).format(".100001")
            @Assert(false)
        } catch (e: IllegalArgumentException) {
            @Assert(e.message.contains("exceeds maximum allowed value"))
        }
        try {
            let _ = Int64(1).format(".9223372036854775807")
            @Assert(false)
        } catch (e: IllegalArgumentException) {
            @Assert(e.message.contains("exceeds maximum allowed value"))
        }
    }

    // Cap boundary: exactly 100000 completes in a single O(N) pass (the old
    // O(N^2) loop needed seconds at this size).
    @TestCase
    func testPrecisionAtCapCompletes(): Unit {
        let r = Int64(1).format(".100000")
        @Assert(r.size, 100000)
    }

    // Width zero-padding path (paddingZero) shares the same O(N) helper:
    // flags '0' + width 100000 completes instantly (O(N^2) version needed
    // seconds) and yields 99999 zeros followed by the value.
    @TestCase
    func testWidthZeroPaddingRegression(): Unit {
        let r = Int64(1).format("0100000")
        @Assert(r.size, 100000)
        @Assert(r[0], 0x30)
        @Assert(r[99999], 0x31)
        let f = Float64(1.0).format("0100000e")
        @Assert(f.size >= 100000)
    }

    // escapeControlCharacters over a long format string completes in O(N):
    // a 100k-char format (control chars trigger escaping) fails verification
    // with IllegalArgumentException, reached only after the linear escape.
    @TestCase
    func testLongFormatEscapeLinear(): Unit {
        let sb = StringBuilder()
        for (_ in 0..100000) {
            sb.append(r'a')
        }
        sb.append(r'\t')
        try {
            let _ = Int64(1).format(sb.toString())
            @Assert(false)
        } catch (e: IllegalArgumentException) {
            @Assert(e.message.contains("Wrong format string"))
        }
    }

    // Semantics regression: zero padding, sign placement, radix specifiers,
    // and precision shorter than the value.
    @TestCase
    func testSemanticsRegression(): Unit {
        @Assert(Int64(5).format(".8"), "00000005")
        @Assert(Int64(-5).format(".8"), "-00000005")
        @Assert(Int64(255).format(".10x"), "00000000ff")
        @Assert(Int64(-42).format(".8X"), "-0000002A")
        @Assert(Int64(123).format(".2"), "123")
        @Assert(UInt64(9).format(".6"), "000009")
        @Assert(UInt64.Max.format(".25"), "0000018446744073709551615")
        @Assert(Int64.Min.format(".25"), "-0000009223372036854775808")
    }
}
