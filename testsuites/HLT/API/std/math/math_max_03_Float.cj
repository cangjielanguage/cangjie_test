/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 * 
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 1

// EXEC: %compiler %cmp_opt %f %cmp_utest_opt -o %output
// RUN-EXEC: %run %run_opt %output %run_utest_opt %run_args
import std.math.*
import std.unittest.*
import std.unittest.testmacro.*
@Test
public class Test_math_max_03_Float {
    @TestCase
    func case01(): Unit {

            // Scenario: public func max(a: Float16, b: Float16): Float16
        //正数和正数比较
        @Expect(max(Float16(5.698754), Float16(8.198754)), Float16(8.198754))
        //顺序
        @Expect(max(Float16(8.198754), Float16(5.698754)), Float16(8.198754))
        //相等的两个数返回较小值
        @Expect(max(Float16(8.198754), Float16(8.198754)), Float16(8.198754))
        //负数和负数
        @Expect(max(Float16(-5.698754), Float16(-8.198754)), Float16(-5.698754))
        //正数和负数
        @Expect(max(Float16(5.698754), Float16(-8.198754)), Float16(5.698754))
        //0和一个数比较
        @Expect(max(Float16(0), Float16(8.198754)), Float16(8.198754))
        @Expect(max(Float16(15), Float16(0)), Float16(15))
            // Scenario: public func max(a: Float32, b: Float32): Float32
        //正数和正数比较,与顺序无关
        @Expect(max(Float32(5.698754), Float32(8.198754)), Float32(8.198754))
        //顺序
        @Expect(max(Float32(8.198754), Float32(5.698754)), Float32(8.198754))
        //相等的两个数返回较小值
        @Expect(max(Float32(8.198754), Float32(8.198754)), Float32(8.198754))
        //负数和负数
        @Expect(max(Float32(-5.698754), Float32(-8.198754)), Float32(-5.698754))
        //正数和负数
        @Expect(max(Float32(5.698754), Float32(-8.198754)), Float32(5.698754))
        //0和一个数比较
        @Expect(max(Float32(0), Float32(8.198754)), Float32(8.198754))
        @Expect(max(Float32(15), Float32(0)), Float32(15))
            // Scenario: public func max(a: Float64, b: Float64): Float64
        //正数和正数比较
        @Expect(max(Float64(5.698754), Float64(8.198754)), Float64(8.198754))
        //顺序
        @Expect(max(Float64(8.198754), Float64(5.698754)), Float64(8.198754))
        //相等的两个数返回较小值
        @Expect(max(Float64(8.198754), Float64(8.198754)), Float64(8.198754))
        //负数和负数
        @Expect(max(Float64(-5.698754), Float64(-8.198754)), Float64(-5.698754))
        //正数和负数
        @Expect(max(Float64(5.698754), Float64(-8.198754)), Float64(5.698754))
        //0和一个数比较
        @Expect(max(Float64(0), Float64(8.198754)), Float64(8.198754))
        @Expect(max(Float64(15), Float64(0)), Float64(15))
    }
}
