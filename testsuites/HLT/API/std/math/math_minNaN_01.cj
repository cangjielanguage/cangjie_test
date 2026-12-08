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
public class Test_math_minNaN_01 {
    @TestCase
    func case01(): Unit {

        var x_F161 = Float16(1.0)
        var y_F161 = Float16(8.0)
            // Scenario: 入参存在nan
        @Expect(Float16.min(nan16, nan16).isNaN(), true)
        @Expect(Float16.min(x_F161, nan16).isNaN(), true)
        @Expect(Float16.min(nan16, y_F161).isNaN(), true)
            // Scenario: 入参不是nan,Inf
        //正数和正数比较
        @Expect(Float16.min(Float16(5.698754), Float16(8.198754)), Float16(5.698754))
        //顺序
        @Expect(Float16.min(Float16(8.198754), Float16(5.698754)), Float16(5.698754))
        //相等的两个数返回较小值
        @Expect(Float16.min(Float16(8.198754), Float16(8.198754)), Float16(8.198754))
        //负数和负数
        @Expect(Float16.min(Float16(-8.198754), Float16(-5.698754)), Float16(-8.198754))
        //正数和负数
        @Expect(Float16.min(Float16(8.198754), Float16(-5.698754)), Float16(-5.698754))
        //0和一个数比较
        @Expect(Float16.min(Float16(0), Float16(8.198754)), Float16(0))
        @Expect(Float16.min(Float16(15), Float16(0)), Float16(0))
            // Scenario: 入参是inf
        @Expect(Float16.min(inf16, Float16(5)), Float16(5), delta: Float16(0.0001))
        @Expect(Float16.min(Float16(5), inf16), Float16(5), delta: Float16(0.0001))
        @Expect(Float16.min(-inf16, Float16(5)), -inf16)
        @Expect(Float16.min(Float16(5), -inf16), -inf16)
        @Expect(Float16.min(inf16, inf16), inf16)
        @Expect(Float16.min(-inf16, inf16), -inf16)
    }
}
