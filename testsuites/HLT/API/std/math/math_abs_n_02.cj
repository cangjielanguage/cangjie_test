/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 * 
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 1
// DEPENDENCE: common.cj
// EXEC: %compiler %cmp_opt %f common.cj %cmp_utest_opt -o %output
// RUN-EXEC: %run %run_opt %output %run_utest_opt %run_args
import std.math.*
import std.unittest.*
import std.unittest.testmacro.*
@Test
public class Test_math_abs_n_02 {
    @TestCase
    func case01(): Unit {

        var m1: Float16 = -956.000000
        var m2: Float16 = 956.000000
        var m3: Float32 = -956.000000
        var m4: Float32 = 956.000000
        var m5: Float64 = -956.000000
        var m6: Float64 = 956.000000
            // Scenario: abs()入参是Float16
        @Expect(abs(m1), m2, delta: 0.0001)
        //x:Float16=（-956）(正常负数)
        @Expect(abs(Float16(-0)), Float16(0.000000), delta: Float16(0.0001))
        //x: Float16=-0 :特殊值
        @Expect(abs(Float16(0)), Float16(0.000000), delta: Float16(0.0001))
        //x: Float16=0 :特殊值
        //x:Float16=（745）（正常正数）
        @Expect(abs(Float16(745)), Float16(745.000000), delta: Float16(0.0001))
            // Scenario: abs()入参是Float32
        @Expect(abs(m3), m4, delta: Float32(0.0001))
        //x:Float32=（-956）(正常负数)
        @Expect(abs(Float32(-0)), Float32(0.000000), delta: Float32(0.0001))
        //x: Float32=-0 :特殊值
        @Expect(abs(Float32(0)), Float32(0.000000), delta: Float32(0.0001))
        //x: Float32=0 :特殊值
        //x:Float32=（745）（正常正数）
        @Expect(abs(Float32(745)), Float32(745.000000), delta: Float32(0.0001))
            // Scenario: abs()入参是Float64
        @Expect(abs(m5), m6, delta: Float64(0.0001))
        //x:Float64=（-956）(正常负数)
        @Expect(abs(Float64(-0)), Float64(0.000000), delta: Float64(0.0001))
        //x: Float64=-0 :特殊值
        @Expect(abs(Float64(0)), Float64(0.000000), delta: Float64(0.0001))
        //x: Float64=0 :特殊值
        //x:Float64=（745）（正常正数）
        @Expect(abs(Float64(745)), Float64(745.000000), delta: Float64(0.0001))
            // Scenario: abs()入参是inf和-inf，判断返回值是inf
        @Expect(abs(inf16).isInf(), true)
        @Expect(abs(-inf16).isInf(), true)
        @Expect(abs(inf32).isInf(), true)
        @Expect(abs(-inf32).isInf(), true)
        @Expect(abs(inf64).isInf(), true)
        @Expect(abs(-inf64).isInf(), true)
            // Scenario: abs()入参是nan和-nan，判断返回值是nan
        @Expect(abs(nan16).isNaN(), true)
        @Expect(abs(-nan16).isNaN(), true)
        @Expect(abs(nan32).isNaN(), true)
        @Expect(abs(-nan32).isNaN(), true)
        @Expect(abs(nan64).isNaN(), true)
        @Expect(abs(-nan64).isNaN(), true)
    }
}
