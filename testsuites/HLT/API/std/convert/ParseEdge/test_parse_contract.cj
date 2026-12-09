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
import std.convert.*

@Test
class TestParseContract {
    @TestCase
    func parseToStringRoundtripExtremes(): Unit {
        @Expect(Int64.parse(Int64.Max.toString()), Int64.Max)
        @Expect(Int64.parse(Int64.Min.toString()), Int64.Min)
        @Expect(UInt64.parse(UInt64.Max.toString()), UInt64.Max)
        @Expect(Int64.parse(Int8.Min.toString()), -128)
        @Expect(Int64.parse(0.toString()), 0)
        @Expect(Int64.parse((-1).toString()), -1)
    }

    @TestCase
    func parseStrictRejections(): Unit {
        @AssertThrows[IllegalArgumentException]({ let _ = Int64.parse(" 42") })
        @AssertThrows[IllegalArgumentException]({ let _ = Int64.parse("") })
        @AssertThrows[IllegalArgumentException]({ let _ = Int64.parse("42abc") })
        @AssertThrows[IllegalArgumentException]({ let _ = Int64.parse("-") })
        @AssertThrows[IllegalArgumentException]({ let _ = Int64.parse("9223372036854775808") })
        @AssertThrows[IllegalArgumentException]({ let _ = Int64.parse("+42") })
    }

    @TestCase
    func parseLenientAcceptance(): Unit {
        @Expect(Int64.parse("0x10"), 16)
        @Expect(Int64.parse("1_000"), 1000)
        @Expect(Int64.parse("007"), 7)
    }

    @TestCase
    func radixBounds(): Unit {
        @Expect(Int64.parse("ff", radix: 16), 255)
        @Expect(Int64.parse("FF", radix: 16), 255)
        @Expect(Int64.parse("777", radix: 8), 511)
        @Expect(Int64.parse("1010", radix: 2), 10)
        @Expect(Int64.parse("zz", radix: 36), 1295)
        @Expect(Int64.parse("-ff", radix: 16), -255)
        @AssertThrows[IllegalArgumentException]({ let _ = Int64.parse("1", radix: 1) })
        @AssertThrows[IllegalArgumentException]({ let _ = Int64.parse("1", radix: 37) })
        @AssertThrows[IllegalArgumentException]({ let _ = Int64.parse("0xff", radix: 16) })
    }

    @TestCase
    func tryParseOptionSemantics(): Unit {
        @Expect(Int64.tryParse("42").getOrThrow(), 42)
        @Expect(Int64.tryParse("abc").isNone(), true)
        @Expect(Int64.tryParse(" 42").isNone(), true)
        @Expect(Int64.tryParse("").isNone(), true)
        @Expect(Int64.tryParse("9223372036854775808").isNone(), true)
        @Expect(Int64.tryParse("ff", radix: 16).getOrThrow(), 255)
    }

    @TestCase
    func float64ParseSpecials(): Unit {
        @Expect(Float64.parse("1.5"), 1.5)
        @Expect(Float64.parse("inf"), Float64.Inf)
        @Expect(Float64.parse("Infinity"), Float64.Inf)
        @Expect(Float64.parse("nan").toString(), "nan")
        @Expect(Float64.parse("1e400"), Float64.Inf)
        @Expect(Float64.parse(" 1.5"), 1.5)
        @AssertThrows[IllegalArgumentException]({ let _ = Float64.parse("1.5.6") })
    }

    @TestCase
    func boolParseIsStrict(): Unit {
        @Expect(Bool.parse("true"), true)
        @Expect(Bool.parse("false"), false)
        @AssertThrows[IllegalArgumentException]({ let _ = Bool.parse("True") })
        @AssertThrows[IllegalArgumentException]({ let _ = Bool.parse("TRUE") })
        @AssertThrows[IllegalArgumentException]({ let _ = Bool.parse("1") })
    }
}
