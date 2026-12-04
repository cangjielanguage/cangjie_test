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
public class Test_math_gcd_02 {
    @TestCase
    func case01(): Unit {

            // Scenario: public func gcd(x: UInt8, y: UInt8): UInt8
        //x,y均为正数且互质
        @Expect(gcd(UInt8(17), UInt8(19)), UInt8(1))
        //顺序不影响最大公约数求法
        @Expect(gcd(UInt8(19), UInt8(17)), UInt8(1))
        //x,y均为正数且有公因数
        @Expect(gcd(UInt8(32), UInt8(72)), UInt8(8))
        //顺序不影响最大公约数求法
        @Expect(gcd(UInt8(32), UInt8(72)), UInt8(8))
        //0和任何数的最大公约数都是0
        @Expect(gcd(UInt8(0), UInt8(5)), UInt8(5))
        //1和任何数的最大公约数都是1
        @Expect(gcd(UInt8(32), UInt8(1)), UInt8(1))
            // Scenario: public func gcd(x: UInt16, y: UInt16): UInt16
        //x,y均为正数且互质
        @Expect(gcd(UInt16(256), UInt16(143)), UInt16(1))
        //顺序不影响最大公约数求法
        @Expect(gcd(UInt16(143), UInt16(256)), UInt16(1))
        //x,y均为正数且有公因数
        @Expect(gcd(UInt16(256), UInt16(128)), UInt16(128))
        //顺序不影响最大公约数求法
        @Expect(gcd(UInt16(256), UInt16(128)), UInt16(128))
        //0和任何数的最大公约数都是0
        @Expect(gcd(UInt16(0), UInt16(256)), UInt16(256))
        //1和任何数的最大公约数都是1
        @Expect(gcd(UInt16(256), UInt16(1)), UInt16(1))

            // Scenario: public func gcd(x: UInt32, y: UInt32): UInt32
        //x,y均为正数且互质
        @Expect(gcd(UInt32(17), UInt32(2147483647)), UInt32(1))
        //顺序不影响最大公约数求法
        @Expect(gcd(UInt32(2147483647), UInt32(17)), UInt32(1))
        //x,y均为正数且有公因数
        @Expect(gcd(UInt32(1024), UInt32(512)), UInt32(512))
        //顺序不影响最大公约数求法
        //0和任何数的最大公约数都是该数的绝对值
        @Expect(gcd(UInt32(0), UInt32(512)), UInt32(512))
        //1和任何数的最大公约数都是1
        @Expect(gcd(UInt32(1), UInt32(512)), UInt32(1))
            // Scenario: public func gcd(x: UInt64, y: UInt64): UInt64
        //x,y均为正数且互质
        @Expect(gcd(UInt64(922337203685477), UInt64(17)), UInt64(1))
        //顺序不影响最大公约数求法
        @Expect(gcd(UInt64(922337203685477), UInt64(17)), UInt64(1))
        //x,y均为正数且有公因数
        @Expect(gcd(UInt64(1024), UInt64(1024000000000000000)), UInt64(1024))
        //顺序不影响最大公约数求法
        @Expect(gcd(UInt64(1024000000000000000), UInt64(1024)), UInt64(1024))
        //0和任何数的最大公约数都是0
        @Expect(gcd(UInt64(0), UInt64(1024000000000000000)), UInt64(1024000000000000000))
        //1和任何数的最大公约数都是1
        @Expect(gcd(UInt64(1024000000000000000), UInt64(1)), UInt64(1))
    }
}
