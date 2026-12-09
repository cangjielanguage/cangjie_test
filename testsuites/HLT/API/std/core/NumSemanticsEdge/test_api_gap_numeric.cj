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
class TestApiGapNumeric {
    @TestCase
    func float16Classification(): Unit {
        @Expect(Float16.MinNormal.isNormal(), true)
        @Expect(Float16.MinNormal > Float16(0.0), true)
        @Expect(Float16.MinNormal < Float16(1.0), true)
        @Expect(Float16.MinNormal.isInf(), false)
        @Expect(Float16.Inf.isInf(), true)
        @Expect(Float16.Inf.isNormal(), false)
        @Expect(Float16.NaN.isNormal(), false)
        @Expect(Float16.NaN.isInf(), false)
        let z: Float16 = 0.0
        @Expect(z.isNormal(), false)
        @Expect(z.isInf(), false)
        let o: Float16 = 1.0
        @Expect(o.isNormal(), true)
        @Expect(o.isInf(), false)
        @Expect(Float16.Max.isInf(), false)
    }

    @TestCase
    func float32And64Classification(): Unit {
        @Expect(Float32.MinNormal > Float32(0.0), true)
        @Expect(Float32.MinNormal < Float32(1.0e-30), true)
        @Expect(Float32.MinNormal.isNormal(), true)
        @Expect(Float32.MinDenormal.isNormal(), false)
        @Expect(Float32.MinDenormal < Float32.MinNormal, true)
        @Expect(Float32.Inf.isInf(), true)
        @Expect(Float32.Max.isInf(), false)
        @Expect(Float64.MinNormal > Float64(0.0), true)
        @Expect(Float64.MinNormal < Float64(1.0e-300), true)
        @Expect(Float64.MinNormal.isNormal(), true)
        @Expect(Float64.MinDenormal.isNormal(), false)
        @Expect(Float64.MinDenormal < Float64.MinNormal, true)
        @Expect(Float64.Inf.isInf(), true)
        @Expect(Float64.Inf.isNormal(), false)
        @Expect(Float64.NaN.isNormal(), false)
        @Expect(Float64.Max.isInf(), false)
    }

    @TestCase
    func intNativeOperators(): Unit {
        let a: IntNative = 5
        let b: IntNative = 9
        @Expect(a < b, true)
        @Expect(b > a, true)
        @Expect(a <= a && a <= b, true)
        @Expect(b >= b && b >= a, true)
        @Expect(a == IntNative(5), true)
        @Expect(a != b, true)
    }

    @TestCase
    func uintNativeOperators(): Unit {
        let ua: UIntNative = 5
        let ub: UIntNative = 9
        @Expect(ua < ub, true)
        @Expect(ub > ua, true)
        @Expect(ua <= ua, true)
        @Expect(ub >= ua, true)
        @Expect(ua == UIntNative(5), true)
        @Expect(ua != ub, true)
    }

    @TestCase
    func uintAlias(): Unit {
        let u: UInt = 42
        @Expect(u == 42, true)
        @Expect(u + 1 == 43 && u * 2 == 84, true)
        @Expect(u > UInt(0), true)
    }
}
