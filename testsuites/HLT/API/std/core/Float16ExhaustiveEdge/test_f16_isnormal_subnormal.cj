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
class TestF16IsNormalSubnormal {
    @TestCase
    func f16SubnormalIsNormalRedPin(): Unit {
        @Expect(Float16.MinDenormal.isNormal(), false)
        let x3 = Float16.MinDenormal * Float16(3.0)
        @Expect(x3.isNormal(), false)
        let half = Float16.MinNormal * Float16(0.5)
        @Expect(half.isNormal(), false)
    }

    @TestCase
    func f16NormalClassificationLocks(): Unit {
        @Expect(Float16.MinNormal.isNormal(), true)
        @Expect(Float16.Max.isNormal(), true)
        let z: Float16 = 0.0
        @Expect(z.isNormal(), false)
        @Expect(Float16.Inf.isNormal(), false)
        @Expect(Float16.NaN.isNormal(), false)
        @Expect(Float16.MinNormal.isInf(), false)
        @Expect(Float16.Inf.isInf(), true)
    }

    @TestCase
    func f32F64SubnormalCorrect(): Unit {
        @Expect(Float32.MinDenormal.isNormal(), false)
        @Expect(Float64.MinDenormal.isNormal(), false)
        @Expect(Float32.MinNormal.isNormal(), true)
        @Expect(Float64.MinNormal.isNormal(), true)
        @Expect(Float32.MinDenormal.isInf(), false)
        @Expect(Float64.MinDenormal.isInf(), false)
    }

    @TestCase
    func f16DenormalOrdering(): Unit {
        @Expect(Float16.MinDenormal < Float16.MinNormal, true)
        @Expect(Float16.MinDenormal > Float16(0.0), true)
    }
}
