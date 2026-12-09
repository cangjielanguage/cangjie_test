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

func pow2Of(k: Int64): Float64 {
    var base: Float64 = 1.0
    if (k >= 0) {
        var n = 0
        while (n < k) { base = base * 2.0; n += 1 }
    } else {
        var n = 0
        while (n < -k) { base = base / 2.0; n += 1 }
    }
    return base
}

func decodeExpectedF64(bits: UInt16): Float64 {
    let b = Int64(bits)
    let sign = (b >> 15) & 1
    let exp = (b >> 10) & 0x1F
    let mant = b & 0x3FF
    var v: Float64 = 0.0
    if (exp == 0) {
        v = Float64(mant) * pow2Of(-24)
    } else if (exp <= 30) {
        v = (1.0 + Float64(mant) / 1024.0) * pow2Of(exp - 15)
    }
    if (sign == 1) { return -v }
    return v
}

@Test
class TestF16Exhaustive {
    @TestCase
    func allBitPatternsDifferential(): Unit {
        var cntNan = 0
        var cntInf = 0
        var cntZero = 0
        var cntSub = 0
        var cntNorm = 0
        var failClass = 0
        var failRoundtrip = 0
        var firstBad = ""

        var i: Int64 = 0
        while (i < 65536) {
            let bits = UInt16(i)
            let v = Float16.fromBits(bits)
            let b = Int64(bits)
            let sign = (b >> 15) & 1
            let exp = (b >> 10) & 0x1F
            let mant = b & 0x3FF

            if (v.toBits() != bits) { failRoundtrip += 1 }

            let f64 = Float64(v)
            var clsOk = false
            if (exp == 31 && mant != 0) {
                cntNan += 1
                clsOk = v.isNaN() && f64.isNaN()
            } else if (exp == 31) {
                cntInf += 1
                if (sign == 1) {
                    clsOk = f64 == -Float64.Inf
                } else {
                    clsOk = f64 == Float64.Inf
                }
            } else if (exp == 0 && mant == 0) {
                cntZero += 1
                clsOk = f64 == 0.0
                if (sign == 1) {
                    clsOk = clsOk && (1.0 / f64 == -Float64.Inf)
                } else {
                    clsOk = clsOk && (1.0 / f64 == Float64.Inf)
                }
            } else {
                if (exp == 0) { cntSub += 1 } else { cntNorm += 1 }
                let expect = decodeExpectedF64(bits)
                clsOk = !v.isNaN() && f64 == expect
            }
            if (!clsOk) {
                failClass += 1
                if (firstBad == "") { firstBad = "bits=${bits}" }
            }

            i += 1
        }

        @Expect(cntNan, 2046)
        @Expect(cntInf, 2)
        @Expect(cntZero, 2)
        @Expect(cntSub, 2046)
        @Expect(cntNorm, 61440)
        @Expect(failClass, 0)
        @Expect(failRoundtrip, 0)
        @Expect(firstBad, "")
    }

    @TestCase
    func valueAnchors(): Unit {
        @Expect(Float16.fromBits(UInt16(0x3C00)).toString(), "1.000000")
        @Expect(Float16.fromBits(UInt16(0x3800)).toString(), "0.500000")
        @Expect(Float16.fromBits(UInt16(0x7BFF)).toString(), "65504.000000")
        @Expect(Float16.fromBits(UInt16(0x4248)).toString(), "3.140625")
    }
}
