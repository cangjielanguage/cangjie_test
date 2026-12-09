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

func opd(v: Duration): Duration { return v }

@Test
class TestDurationEdge {
    @TestCase
    func boundaryArithmeticThrows(): Unit {
        @AssertThrows[ArithmeticException](Duration.Max + Duration.nanosecond)
        @AssertThrows[ArithmeticException](Duration.Min - Duration.nanosecond)
        @AssertThrows[ArithmeticException](Duration.Max * 2)
        @AssertThrows[ArithmeticException](Duration.Max - Duration.Min)
        @AssertThrows[ArithmeticException](Duration.Min.abs())
        @AssertThrows[ArithmeticException](Duration.Max.toMilliseconds())
    }

    @TestCase
    func divisionIsExactNotRounded(): Unit {
        @Expect((opd(Duration.second) * -3) / 2, opd(Duration.millisecond) * -1500)
        @Expect((opd(Duration.second) * 3) / 2, opd(Duration.millisecond) * 1500)
        @Expect((opd(Duration.second) / 2).toString(), "500ms")
    }

    @TestCase
    func divDurationReturnsFloat64Seconds(): Unit {
        @Expect(Duration.second / Duration.millisecond, 1000.0)
        @Expect(Duration.millisecond / Duration.second, 0.001)
        @Expect(Duration.day / Duration.hour, 24.0)
        @AssertThrows[IllegalArgumentException](Duration.second / Duration.Zero)
        @AssertThrows[IllegalArgumentException](Duration.Zero / Duration.Zero)
    }

    @TestCase
    func unitConversionTruncatesTowardZero(): Unit {
        @Expect((opd(Duration.second) * 5400).toHours(), 1)
        @Expect((opd(Duration.second) * -5400).toHours(), -1)
        @Expect((opd(Duration.second) * 90).toMinutes(), 1)
    }

    @TestCase
    func toStringFormats(): Unit {
        @Expect(Duration.millisecond.toString(), "1ms")
        @Expect(Duration.microsecond.toString(), "1us")
        @Expect(Duration.nanosecond.toString(), "1ns")
        @Expect((opd(Duration.second) * -90).toString(), "-1m30s")
        @Expect((opd(Duration.hour) + opd(Duration.minute) * 30 + opd(Duration.second) * 7).toString(), "1h30m7s")
        @Expect(Duration.Min.toString(), "-106751991167300d15h30m8s")
    }

    @TestCase
    func symmetryAndCompare(): Unit {
        @Expect(Duration.Max * -1, Duration.Max * -1)
        @Expect((Duration.Max * -1).toString(), "-106751991167300d15h30m7s999ms999us999ns")
        @Expect(Duration.Min < Duration.Zero, true)
        @Expect(Duration.second * 0, Duration.Zero)
    }
}
