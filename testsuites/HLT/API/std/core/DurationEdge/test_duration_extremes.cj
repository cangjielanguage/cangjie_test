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

func probeD(body: () -> Duration): String {
    try {
        return "OK ${body().toString()}"
    } catch (e: Exception) {
        return "THROW ${e.toString()}"
    } catch (e: Error) {
        return "ERROR ${e.toString()}"
    }
}

@Test
class TestDurationExtremes {
    @TestCase
    func compareExtremes(): Unit {
        @Expect(Duration.Max.compare(Duration.Min) == Ordering.GT, true)
        @Expect(Duration.Min.compare(Duration.Max) == Ordering.LT, true)
        @Expect(Duration.Max.compare(Duration.Max) == Ordering.EQ, true)
        @Expect(Duration.Min.compare(Duration.Min) == Ordering.EQ, true)
        @Expect(Duration.Min < Duration.Zero, true)
    }

    @TestCase
    func addBoundaries(): Unit {
        @Expect(probeD({ => Duration.Min + Duration.second }).startsWith("OK"), true)
        @Expect((Duration.Min + Duration.second).toString(), "-106751991167300d15h30m7s")
        @Expect(probeD({ => Duration.Max + Duration.nanosecond }).contains("Duration value overflow."), true)
    }

    @TestCase
    func maxNegate(): Unit {
        @Expect((Duration.Max * -1).toSeconds(), -9223372036854775807)
    }
}
