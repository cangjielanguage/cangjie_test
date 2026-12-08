/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// DEPENDENCE: common.cj
// EXEC: %compiler %cmp_opt %f common.cj %cmp_utest_opt -o %output
// RUN-EXEC: %run %run_opt %output %run_utest_opt %run_args
import std.math.*
import std.unittest.*
import std.unittest.testmacro.*
@Test
public class Test_math_clamp_n_01 {
    @TestCase
    func case01(): Unit {

            // Scenario: clamp（）函数入参是Float16，且min<max
        @Expect(clamp(Float16(5.83), Float16(3.98), Float16(9.45)), Float16(5.83), delta: Float16(0.0001))
        //min<x<max
        @Expect(clamp(Float16(-5.83), Float16(-10.98), Float16(-3.45)), Float16(-5.83), delta: Float16(0.0001))
        //min<x<max
        @Expect(clamp(Float16(5.83), Float16(8.98), Float16(9.45)), Float16(8.98), delta: Float16(0.0001))
        //x<min
        @Expect(clamp(Float16(-5.83), Float16(8.98), Float16(9.45)), Float16(8.98), delta: Float16(0.0001))
        //x<min
        @Expect(clamp(Float16(45.83), Float16(8.98), Float16(9.45)), Float16(9.45), delta: Float16(0.0001))
        //x>max
        @Expect(clamp(Float16(-45.83), Float16(-128.98), Float16(-99.45)), Float16(-99.45), delta: Float16(0.0001))
        //x>max
        @Expect(clamp(Float16(5.83), Float16(-inf16), Float16(inf16)), Float16(5.83), delta: Float16(0.0001))
        //x,y均是inf
        @Expect(clamp(Float16(inf16), Float16(3.98), Float16(9.45)), Float16(9.45), delta: Float16(0.0001))
        @Expect(clamp(Float16(5.83), Float16(-inf16), Float16(9.45)), Float16(5.83), delta: Float16(0.0001))
        @Expect(clamp(Float16(5.83), Float16(8.98), Float16(inf16)), Float16(8.98), delta: Float16(0.0001))
            // Scenario: clamp（）函数入参是Float32，且min<max
        @Expect(clamp(Float32(5.83), Float32(3.98), Float32(9.45)), Float32(5.83), delta: Float32(0.0001))
        //min<x<max
        @Expect(clamp(Float32(-5.83), Float32(-10.98), Float32(-3.45)), Float32(-5.83), delta: Float32(0.0001))
        //min<x<max
        @Expect(clamp(Float32(5.83), Float32(8.98), Float32(9.45)), Float32(8.98), delta: Float32(0.0001))
        //x<min
        @Expect(clamp(Float32(-5.83), Float32(8.98), Float32(9.45)), Float32(8.98), delta: Float32(0.0001))
        //x<min
        @Expect(clamp(Float32(45.83), Float32(8.98), Float32(9.45)), Float32(9.45), delta: Float32(0.0001))
        //x>max
        @Expect(clamp(Float32(-45.83), Float32(-128.98), Float32(-99.45)), Float32(-99.45), delta: Float32(0.0001))
        //x>max
        @Expect(clamp(Float32(5.83), Float32(-inf32), Float32(inf32)), Float32(5.83), delta: Float32(0.0001))
        //x,y均是inf
        @Expect(clamp(Float32(inf32), Float32(3.98), Float32(9.45)), Float32(9.45), delta: Float32(0.0001))
        @Expect(clamp(Float32(5.83), Float32(-inf32), Float32(9.45)), Float32(5.83), delta: Float32(0.0001))
        @Expect(clamp(Float32(5.83), Float32(8.98), Float32(inf32)), Float32(8.98), delta: Float32(0.0001))
            // Scenario: clamp（）函数入参是Float64，且min<max
        @Expect(clamp(Float64(5.83), Float64(3.98), Float64(9.45)), Float64(5.83), delta: Float64(0.0001))
        //min<x<max
        @Expect(clamp(Float64(-5.83), Float64(-10.98), Float64(-3.45)), Float64(-5.83), delta: Float64(0.0001))
        //min<x<max
        @Expect(clamp(Float64(5.83), Float64(8.98), Float64(9.45)), Float64(8.98), delta: Float64(0.0001))
        //x<min
        @Expect(clamp(Float64(-5.83), Float64(8.98), Float64(9.45)), Float64(8.98), delta: Float64(0.0001))
        //x<min
        @Expect(clamp(Float64(45.83), Float64(8.98), Float64(9.45)), Float64(9.45), delta: Float64(0.0001))
        //x>max
        @Expect(clamp(Float64(-45.83), Float64(-128.98), Float64(-99.45)), Float64(-99.45), delta: Float64(0.0001))
        //x>max
        @Expect(clamp(Float64(5.83), Float64(-inf64), Float64(inf64)), Float64(5.83), delta: Float64(0.0001))
        @Expect(clamp(Float64(inf64), Float64(3.98), Float64(9.45)), Float64(9.45), delta: Float64(0.0001))
        @Expect(clamp(Float64(5.83), Float64(-inf64), Float64(9.45)), Float64(5.83), delta: Float64(0.0001))
        @Expect(clamp(Float64(5.83), Float64(8.98), Float64(inf64)), Float64(8.98), delta: Float64(0.0001))
            // Scenario: v是nan，返回nan
        @Expect(clamp(Float16(nan16), Float16(3.98), Float16(9.45)).isNaN(), true)
        @Expect(clamp(Float32(nan32), Float32(8.98), Float32(9.45)).isNaN(), true)
        @Expect(clamp(Float64(nan64), Float64(3.98), Float64(9.45)).isNaN(), true)
    }
}
