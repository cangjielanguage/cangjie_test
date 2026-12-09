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

func opf64(v: Float64): Float64 { return v }
func opf32(v: Float32): Float32 { return v }
func opf16(v: Float16): Float16 { return v }
func opu16(v: UInt16): UInt16 { return v }

@Test
class TestFloatSemantics {
    @TestCase
    func floatDivZeroIsIeeeNotThrow(): Unit {
        let one = opf64(1.0)
        let zero = opf64(0.0)
        @Expect(one / zero, Float64.Inf)
        @Expect(-one / zero, -Float64.Inf)
        @Expect((zero / zero).isNaN(), true)
    }

    @TestCase
    func nanSemanticsIeee(): Unit {
        let nan = opf64(0.0) / opf64(0.0)
        @Expect(nan == nan, false)
        @Expect(nan != nan, true)
        @Expect(nan < 1.0, false)
        @Expect(nan > 1.0, false)
        @Expect(nan.isNaN(), true)
        @Expect(nan.toString(), "nan")
    }

    @TestCase
    func infToStringLowercase(): Unit {
        let pinf = opf64(1.0) / opf64(0.0)
        @Expect(pinf.toString(), "inf")
        @Expect((-pinf).toString(), "-inf")
        @Expect(pinf > Float64.Max, true)
        @Expect(pinf + pinf, Float64.Inf)
        @Expect((pinf - pinf).isNaN(), true)
    }

    @TestCase
    func negZeroContract(): Unit {
        let nzero = opf64(-0.0)
        let pzero = opf64(0.0)
        @Expect(nzero == pzero, true)
        @Expect(nzero.hashCode(), pzero.hashCode())
        @Expect(1.0 / nzero, -Float64.Inf)
        @Expect(nzero.toString(), "-0.000000")
    }

    @TestCase
    func toStringFixedSixDecimals(): Unit {
        @Expect(opf64(1.5).toString(), "1.500000")
        @Expect(opf64(3.14).toString(), "3.140000")
        @Expect((opf64(0.1) + opf64(0.2)).toString(), "0.300000")
        @Expect(opf64(1.0e20).toString(), "100000000000000000000.000000")
        @Expect(Float32.Max.toString() != Float64.Max.toString(), true)
    }

    @TestCase
    func fromBitsRoundtrip(): Unit {
        @Expect(Float64.fromBits(opf64(3.14).toBits()), opf64(3.14))
        @Expect(Float32.fromBits(opf32(3.14f32).toBits()), opf32(3.14f32))
        @Expect(Float16.fromBits(opf16(3.14f16).toBits()), opf16(3.14f16))
        @Expect(Float64.fromBits(Float64.NaN.toBits()).isNaN(), true)
    }

    @TestCase
    func float16Specials(): Unit {
        let f16nan = Float16.fromBits(opu16(0x7E00))
        let f16inf = Float16.fromBits(opu16(0x7C00))
        @Expect(f16nan.isNaN(), true)
        @Expect(f16inf == Float16.Inf, true)
        @Expect(opf16(3.14f16).toString(), "3.140625")
        @Expect(Float16.Max.toString(), "65504.000000")
        @Expect(Float16.Max + opf16(1.0f16), Float16.Max)
        @Expect(Float64(opf16(0.1f16)).toString(), "0.099976")
    }
}
