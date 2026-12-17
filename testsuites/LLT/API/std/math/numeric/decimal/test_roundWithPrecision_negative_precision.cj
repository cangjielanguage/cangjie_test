/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */
// EXEC: %compiler %cmp_opt %f -o %output %cmp_utest_opt
// RUN-EXEC-PIPE-0: %run %run_opt %output %run_utest_opt %run_args 

import std.math.numeric.*
import std.math.*
import std.collection.*

// Regression for issue #1459: roundWithPrecision entered an infinite loop when
// precision was negative: the loop condition roundPrecision = rePrecision -
// precision > 0 stayed true forever (e.g. Decimal.parse("123") has precision 3,
// roundWithPrecision(-1) keeps roundPrecision at 4 since doRoundWithCtx does
// not change a 3-digit value). The same reachable long-blocking loop exists
// inside mul() for powWithPrecision with a negative precision, and
// divWithPrecision used to depend on roundWithPrecision's guard indirectly.
// precision is the number of significant digits, so a negative value is an
// invalid argument and must throw IllegalArgumentException immediately in all
// three APIs (matching Java MathContext semantics), instead of hanging.

@Test
class RoundWithPrecisionNegativePrecisionTest {
    // The original hang PoC and further negative precision cases
    @TestCase
    func negativePrecisionThrows(): Unit {
        let cases: Array<(String, Int64)> = [
            ("123", -1),
            ("123", -2),
            ("1.5", -1),
            ("123456.789", -3),
            ("0", -1),
            ("0.000001", -7),
            ("123", Int64.Min),
        ]
        for ((input, pre) in cases) {
            try {
                Decimal.parse(input).roundWithPrecision(pre)
                @Assert(false)
            } catch (e: IllegalArgumentException) {
                @Assert(true)
            }
        }
    }

    // powWithPrecision with a negative precision used to be a reachable
    // long blocker: powWithPrecision(1, -1) spent ~35 s inside mul()'s
    // rounding loop (roundPrecision = resPrecision - precision stayed
    // positive) before failing with OverflowException. divWithPrecision used
    // to rely on roundWithPrecision's guard indirectly. Both now reject a
    // negative precision up front, consistent with roundWithPrecision.
    @TestCase
    func negativePrecisionPowAndDivThrows(): Unit {
        let d = Decimal.parse("2")
        let other = Decimal(3)
        let cases: Array<(Int64, Int64)> = [
            (1, -1),
            (1, Int64.Min),
            (10, -5),
        ]
        for ((n, pre) in cases) {
            try {
                d.powWithPrecision(n, pre)
                @Assert(false)
            } catch (e: IllegalArgumentException) {
                @Assert(true)
            }
        }
        for (pre in [-1, Int64.Min]) {
            try {
                d.divWithPrecision(other, pre)
                @Assert(false)
            } catch (e: IllegalArgumentException) {
                @Assert(true)
            }
        }
    }

    // Callers that forward a user-provided negative precision to
    // roundWithPrecision used to hang; they must now throw
    @TestCase
    func negativePrecisionViaSqrtThrows(): Unit {
        try {
            Decimal.parse("9").sqrtWithPrecision(-1)
            @Assert(false)
        } catch (e: IllegalArgumentException) {
            @Assert(true)
        }
    }

    // precision == 0 keeps the value unchanged (documented behavior)
    @TestCase
    func precisionZeroKeepsValue(): Unit {
        @Expect(Decimal.parse("123").roundWithPrecision(0).toString(), "123")
        @Expect(Decimal.parse("1.234").roundWithPrecision(0).toString(), "1.234")
        @Expect(Decimal.parse("-0.5").roundWithPrecision(0, roundingMode: Down).toString(), "-0.5")
    }

    // Positive precision rounding must behave as before the fix
    @TestCase
    func positivePrecisionRegression(): Unit {
        @Expect(Decimal.parse("1.234").roundWithPrecision(2).toString(), "1.2")
        // HalfEven: ties round to the even digit
        @Expect(Decimal.parse("1.25").roundWithPrecision(2).toString(), "1.2")
        @Expect(Decimal.parse("1.35").roundWithPrecision(2).toString(), "1.4")
        // precision >= this.precision returns the value unchanged
        @Expect(Decimal.parse("123").roundWithPrecision(3).toString(), "123")
        @Expect(Decimal.parse("123").roundWithPrecision(10).toString(), "123")
        // explicit rounding modes
        @Expect(Decimal.parse("1.25").roundWithPrecision(2, roundingMode: Up).toString(), "1.3")
        @Expect(Decimal.parse("1.25").roundWithPrecision(2, roundingMode: Down).toString(), "1.2")
        @Expect(Decimal.parse("1.25").roundWithPrecision(2, roundingMode: HalfUp).toString(), "1.3")
        // negative numbers
        @Expect(Decimal.parse("-1.25").roundWithPrecision(2, roundingMode: HalfUp).toString(), "-1.3")
        @Expect(Decimal.parse("-1.25").roundWithPrecision(2, roundingMode: HalfEven).toString(), "-1.2")
    }

    // Positive precision pow/div must behave as before the fix
    @TestCase
    func powAndDivPositivePrecisionRegression(): Unit {
        @Expect(Decimal(2).powWithPrecision(3, 0, roundingMode: HalfEven).toString(), "8")
        @Expect(Decimal(2).powWithPrecision(10, 5).toString(), "1024")
        @Expect(Decimal(2).divWithPrecision(Decimal(3), 5).toString(), "0.66667")
        @Expect(Decimal.parse("1").divWithPrecision(Decimal.parse("3"), 34).toString(), "0.3333333333333333333333333333333333")
    }
}
