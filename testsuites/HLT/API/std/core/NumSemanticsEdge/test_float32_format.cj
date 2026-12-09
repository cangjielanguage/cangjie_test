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

func f32(v: Float32): Float32 { return v }

@Test
class TestFloat32Format {
    @TestCase
    func f32FixedSixDecimals(): Unit {
        @Expect(f32(1.5f32).toString(), "1.500000")
        @Expect(f32(1.0f32).toString(), "1.000000")
        @Expect(f32(0.5f32).toString(), "0.500000")
        @Expect(f32(100.0f32).toString(), "100.000000")
        @Expect(f32(-1.5f32).toString(), "-1.500000")
    }

    @TestCase
    func f32Specials(): Unit {
        @Expect(f32(0.0f32 / 0.0f32).toString(), "nan")
        @Expect(f32(1.0f32 / 0.0f32).toString(), "inf")
        @Expect(f32(-1.0f32 / 0.0f32).toString(), "-inf")
        @Expect((-0.0f32).toString(), "-0.000000")
    }

    @TestCase
    func f32LargeFixedExpansion(): Unit {
        @Expect(f32(1.0e10f32).toString(), "10000000000.000000")
        let maxStr = Float32.Max.toString()
        @Expect(maxStr.endsWith(".000000"), true)
        @Expect(maxStr.size > 30, true)
    }

    @TestCase
    func f32UnderflowToZeroPoint(): Unit {
        @Expect(f32(1.0e-10f32).toString(), "0.000000")
        @Expect(Float32.MinDenormal.toString(), "0.000000")
    }

    @TestCase
    func integerExtremesRoundtripToString(): Unit {
        @Expect(Int8.Max.toString(), "127")
        @Expect(Int8.Min.toString(), "-128")
        @Expect(Int16.Max.toString(), "32767")
        @Expect(Int16.Min.toString(), "-32768")
        @Expect(Int32.Max.toString(), "2147483647")
        @Expect(Int32.Min.toString(), "-2147483648")
        @Expect(Int64.Max.toString(), "9223372036854775807")
        @Expect(Int64.Min.toString(), "-9223372036854775808")
        @Expect(UInt8.Max.toString(), "255")
        @Expect(UInt16.Max.toString(), "65535")
        @Expect(UInt32.Max.toString(), "4294967295")
        @Expect(UInt64.Max.toString(), "18446744073709551615")
        @Expect(Byte.Max.toString(), "255")
        @Expect((-1i8).toString(), "-1")
    }

    @TestCase
    func hashCodeIdentityFamily(): Unit {
        @Expect(Int8(42).hashCode(), 42)
        @Expect(Int16(-42).hashCode(), -42)
        @Expect(UInt64(42).hashCode(), 42)
        @Expect(true.toString(), "true")
        @Expect(false.toString(), "false")
    }
}
