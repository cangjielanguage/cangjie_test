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

func probeF(body: () -> Float64): String {
    try {
        return "OK ${body().toString()}"
    } catch (e: Exception) {
        return "THROW ${e.toString()}"
    } catch (e: Error) {
        return "ERROR ${e.toString()}"
    }
}

@Test
class TestFloatTriangle {
    @TestCase
    func zeroTriangle(): Unit {
        let pz: Float64 = 0.0
        let nz: Float64 = -0.0
        @Expect(pz == nz, true)
        @Expect(nz.compare(pz) == Ordering.EQ, true)
        @Expect(pz.hashCode() == nz.hashCode(), true)
        let pz16: Float16 = 0.0
        let nz16: Float16 = -0.0
        @Expect(pz16.hashCode() == nz16.hashCode(), true)
    }

    @TestCase
    func nanTriangle(): Unit {
        let nan = Float64.NaN
        @Expect(nan == nan, false)
        @Expect(nan.compare(nan) == Ordering.EQ, true)
        @Expect(nan.compare(1.0) == Ordering.EQ && (1.0).compare(nan) == Ordering.EQ, true)
        @Expect(nan.compare(-Float64.Inf) == Ordering.EQ && Float64.Inf.compare(nan) == Ordering.EQ, true)
        @Expect(nan.hashCode() == Float64.NaN.hashCode(), true)
        @Expect(nan.compare(2.0) == Ordering.EQ, true)
    }

    @TestCase
    func f16f32Family(): Unit {
        @Expect(Float16.NaN.compare(Float16(1.0)) == Ordering.EQ, true)
        @Expect(Float32.NaN.compare(Float32(1.0)) == Ordering.EQ, true)
    }

    @TestCase
    func maxSplitLock(): Unit {
        let nan2 = Float64.NaN
        @Expect(max(nan2, 1.0, []), 1.0)
        @Expect(max(1.0, nan2, []).isNaN(), true)
        @Expect(Float64.max(nan2, 1.0).isNaN(), true)
        @Expect(Float64.min(nan2, 1.0).isNaN(), true)
        @Expect(Float16.max(Float16.NaN, Float16(1.0)).isNaN(), true)
        @Expect(Float32.max(Float32.NaN, Float32(1.0)).isNaN(), true)
    }
}
