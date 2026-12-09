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

func probeI(body: () -> Int64): String {
    try {
        return "OK ${body()}"
    } catch (e: Exception) {
        return "THROW ${e.toString()}"
    } catch (e: Error) {
        return "ERROR ${e.toString()}"
    }
}

func probeI32(body: () -> Int32): String {
    try {
        return "OK ${body()}"
    } catch (e: Exception) {
        return "THROW ${e.toString()}"
    } catch (e: Error) {
        return "ERROR ${e.toString()}"
    }
}

func probeF32(body: () -> Float32): String {
    try {
        return "OK ${body()}"
    } catch (e: Exception) {
        return "THROW ${e.toString()}"
    } catch (e: Error) {
        return "ERROR ${e.toString()}"
    }
}

func probeF16(body: () -> Float16): String {
    try {
        return "OK ${body()}"
    } catch (e: Exception) {
        return "THROW ${e.toString()}"
    } catch (e: Error) {
        return "ERROR ${e.toString()}"
    }
}

func opf(v: Float64): Float64 { return v }
func opi(v: Int64): Int64 { return v }

@Test
class TestConvMatrix {
    @TestCase
    func floatToIntChecked(): Unit {
        let nan = Float64.NaN
        let inf = Float64.Inf
        @Expect(probeI({ => Int64(opf(nan)) }).startsWith("THROW OverflowException"), true)
        @Expect(probeI({ => Int64(opf(inf)) }).startsWith("THROW OverflowException"), true)
        @Expect(probeI({ => Int64(opf(-inf)) }).startsWith("THROW OverflowException"), true)
        @Expect(probeI({ => Int64(opf(1.0e19)) }).startsWith("THROW OverflowException"), true)
        @Expect(probeI({ => Int64(opf(-1.0e19)) }).startsWith("THROW OverflowException"), true)
    }

    @TestCase
    func truncAndNarrow(): Unit {
        @Expect(Int64(opf(0.5)), 0)
        @Expect(Int64(opf(-0.5)), 0)
        @Expect(Int64(opf(-0.0)), 0)
        @Expect(Int64(opf(1.9)), 1)
        @Expect(Int64(opf(-1.9)), -1)
        @Expect(probeI32({ => Int32(opf(1.0e30)) }).startsWith("THROW OverflowException"), true)
    }

    @TestCase
    func intToFloatRounding(): Unit {
        @Expect(Float64(opi(0x20_0000_0000_0001)), 9007199254740992.0)
        @Expect(Float64(opi(0x7FFF_FFFF_FFFF_FFFF)), 9223372036854775808.0)
        @Expect(Float64(opi(-0x8000_0000_0000_0000)), -9223372036854775808.0)
        @Expect(Float64(UInt64.Max), 18446744073709551616.0)
    }

    @TestCase
    func floatNarrowSilent(): Unit {
        @Expect(probeF32({ => Float32(opf(1.0e300)) }), "OK inf")
        @Expect(probeF16({ => Float16(opf(1.0e-300)) }), "OK 0.000000")
        @Expect(probeF16({ => Float16(opf(70000.0)) }), "OK inf")
        @Expect(probeF16({ => Float16(opf(65504.0)) }), "OK 65504.000000")
        @Expect(probeF16({ => Float16(opf(65504.0)) * Float16(2.0) }), "OK inf")
    }

    @TestCase
    func parseCrossCheck(): Unit {
        @Expect(Int64(opf(1.5)), 1)
    }
}
