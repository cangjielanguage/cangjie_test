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
class TestDurationBasics {
    @TestCase
    func lowercaseConsts(): Unit {
        @Expect(Duration.millisecond * 1000, Duration.second)
        @Expect(Duration.microsecond * 1000, Duration.millisecond)
        @Expect(Duration.nanosecond * 1000, Duration.microsecond)
        @Expect(Duration.second * 60, Duration.minute)
        @Expect(Duration.minute * 60, Duration.hour)
        @Expect(Duration.hour * 24, Duration.day)
    }

    @TestCase
    func uppercaseMaxZeroMin(): Unit {
        @Expect(Duration.Zero != Duration.second, true)
        @Expect(Duration.second > Duration.millisecond, true)
        @Expect(Duration.Max > Duration.day, true)
        @Expect(Duration.Min < Duration.Zero, true)
        @Expect(Duration.Zero == Duration.Zero * 5, true)
    }

    @TestCase
    func arithmeticAndDivision(): Unit {
        let twoDays = Duration.day + Duration.day
        @Expect(twoDays == Duration.day * 2, true)
        @Expect(Duration.day / Duration.hour, 24.0)
    }

    @TestCase
    func toStringFormats(): Unit {
        @Expect(Duration.second.toString(), "1s")
        @Expect(Duration.Zero.toString(), "0s")
        @Expect(Duration.day.toString(), "1d")
        @Expect(Duration.hour.toString(), "1h")
        @Expect(Duration.Max.toString(), "106751991167300d15h30m7s999ms999us999ns")
    }
}
