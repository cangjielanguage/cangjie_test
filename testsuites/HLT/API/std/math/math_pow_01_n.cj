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
import std.math as smath
import std.random.*
import std.unittest.*
import std.unittest.testmacro.*

foreign func pow(x: Float64, y: Float64): Float64
@Test
public class Test_math_pow_01_n {
    @TestCase
    func case01(): Unit {

        var rdm: Random = Random()
        var Base: Float64 = rdm.nextFloat64() * Float64.Max
        var Base_smaller: Float64 = rdm.nextFloat64()
        var Exponent: Float64 = rdm.nextFloat64() * Float64.Max
        var Exponent_smaller: Float64 = rdm.nextFloat64()
        var Exponent_100: Float64 = rdm.nextFloat64() * 100.0
        var Exponent_1000: Float64 = rdm.nextFloat64() * 1000.0

        var ExponentInt32: Int32 = rdm.nextInt32()
        var ExponentInt64: Int64 = rdm.nextInt64()

        func cfunction(base: Float64, exponent: Float64): Float64 {
            return unsafe { pow(base, exponent) }
        }

        //求奇偶数 flag 1:奇数 2：偶数
        func to_odd_Or_even(x: Int32, flag: Int32): Int32 {
            if (flag == 1) {
                return (x / 2 * 2) + 1
            } else {
                return x / 2 * 2
            }
        }

        //求正负数 flag 1:positive 2:Negative
        func to_positive_Or_Negative(x: Int32, flag: Int32): Int32 {
            if (flag == 1) {
                return abs(x)
            } else {
                return abs(x) * (-1)
            }
        }

        func to_positive_Or_Negative(x: Float64, flag: Int32): Float64 {
            if (flag == 1) {
                return abs(x)
            } else {
                return abs(x) * (-1.0)
            }
        }

        func not_1(x: Float64): Float64 {
            if (abs(x) >= 0.999999999999999 && abs(x) <= 1.000000000000001) {
                return rdm.nextFloat64()
            } else {
                return x
            }
        }

            // Scenario: Float64：边界值验证
        @Expect(smath.pow(Float64.Max, Float64(1.0)), Float64.Max)
        @Expect(smath.pow(Float64.Min, Float64(1.0)), Float64.Min)
        @Expect(smath.pow(Float64(1.1), Float64(0.0)), Float64(1.0))

            // Scenario: Float64：base,exponent 均为Float64随机数与C语言math库对比验证
        @Expect(smath.pow(Base, Exponent), cfunction(Base, Exponent))
        @Expect(smath.pow(Base, Exponent_smaller), cfunction(Base, Exponent_smaller))
        @Expect(smath.pow(Base_smaller, Exponent), cfunction(Base_smaller, Exponent))
        @Expect(smath.pow(Base_smaller, Exponent_smaller), cfunction(Base_smaller, Exponent_smaller))
        @Expect(smath.pow(to_positive_Or_Negative(Base, 2), to_positive_Or_Negative(Exponent, 2)), cfunction(
                            to_positive_Or_Negative(Base, 2), to_positive_Or_Negative(Exponent, 2)))
        @Expect(smath.pow(to_positive_Or_Negative(Base_smaller, 2), to_positive_Or_Negative(Exponent, 2)), cfunction(
                            to_positive_Or_Negative(Base_smaller, 2), to_positive_Or_Negative(Exponent, 2)))
        @Expect(smath.pow(Base, Exponent_100), cfunction(Base, Exponent_100))
        @Expect(smath.pow(Base, Exponent_1000), cfunction(Base, Exponent_1000))

            // Scenario: Float64：一些特殊情况需要明确求幂表达式的值
        @Expect(smath.pow(Base, Float64(0.0)), Float64(1.0))
        @Expect(smath.pow(Base, Float64(-0.0)), Float64(1.0))
        @Expect(smath.pow(Float64(0.0), Float64(to_positive_Or_Negative(to_odd_Or_even(ExponentInt32, 1), 2))), inf64)
        @Expect(smath.pow(Float64(-0.0), Float64(to_positive_Or_Negative(to_odd_Or_even(ExponentInt32, 1), 2))), -inf64)
        @Expect(smath.pow(Float64(0.0), -inf64), inf64)
        @Expect(smath.pow(Float64(-0.0), -inf64), inf64)
        @Expect(smath.pow(Float64(0.0), inf64), Float64(0.0))
        @Expect(smath.pow(Float64(-0.0), inf64), Float64(0.0))
        @Expect(smath.pow(Float64(0.0), Float64(to_positive_Or_Negative(to_odd_Or_even(ExponentInt32, 1), 1))), Float64(0.0))
        @Expect(smath.pow(Float64(-0.0), Float64(to_positive_Or_Negative(to_odd_Or_even(ExponentInt32, 1), 1))), Float64(-0.0))
        @Expect(smath.pow(Float64(-1.0), inf64), Float64(1.0))
        @Expect(smath.pow(Float64(-1.0), -inf64), Float64(1.0))
        @Expect(smath.pow(Float64(1.0), Exponent), Float64(1.0))
        @Expect(smath.pow(Base_smaller, inf64), Float64(0.0))
        @Expect(smath.pow(to_positive_Or_Negative(Base_smaller, 2), inf64), Float64(0.0))
        @Expect(smath.pow(Base_smaller + 1.0, inf64), inf64)
        @Expect(smath.pow(to_positive_Or_Negative(Base_smaller, 2) - 1.0, inf64), inf64)
        @Expect(smath.pow(Base_smaller, -inf64), inf64)
        @Expect(smath.pow(to_positive_Or_Negative(Base_smaller, 2), -inf64), inf64)
        @Expect(smath.pow(Base_smaller + 1.0, -inf64), Float64(0.0))
        @Expect(smath.pow(to_positive_Or_Negative(Base_smaller, 2) - 1.0, -inf64), Float64(0.0))
        @Expect(smath.pow(inf64, to_positive_Or_Negative(Exponent, 2)), Float64(0.0))
        @Expect(smath.pow(inf64, to_positive_Or_Negative(Exponent, 1)), inf64)
        @Expect(smath.pow(-inf64, Float64(to_positive_Or_Negative(to_odd_Or_even(ExponentInt32, 1), 2))), Float64(0.0))
        @Expect(smath.pow(-inf64, Float64(to_positive_Or_Negative(to_odd_Or_even(ExponentInt32, 1), 1))), -inf64)
        @Expect(smath.pow(-inf64, Float64(to_positive_Or_Negative(to_odd_Or_even(ExponentInt32, 2), 2))), Float64(0.0))
        @Expect(smath.pow(-inf64, Float64(to_positive_Or_Negative(to_odd_Or_even(ExponentInt32, 2), 1))), inf64)
        @Expect(smath.pow(Float64(0.0), Float64(to_positive_Or_Negative(to_odd_Or_even(ExponentInt32, 2), 2))), inf64)
        @Expect(smath.pow(Float64(-0.0), Float64(to_positive_Or_Negative(to_odd_Or_even(ExponentInt32, 2), 2))), inf64)
        @Expect(smath.pow(Float64(0.0), Float64(to_positive_Or_Negative(to_odd_Or_even(ExponentInt32, 2), 1))), Float64(0.0))
        @Expect(smath.pow(Float64(-0.0), Float64(to_positive_Or_Negative(to_odd_Or_even(ExponentInt32, 2), 1))), Float64(0.0))

            // Scenario: Float64,Int64：边界值验证
        @Expect(smath.pow(Float64.Max, Int64(1)), Float64.Max)
        @Expect(smath.pow(Float64.Min, Int64(1)), Float64.Min)
        @Expect(smath.pow(Float64(1.1), Int64(0)), Float64(1.0))

            // Scenario: base是Float64,exponent是整数Int64
        @Expect(smath.pow(Float64(2.2), Int64(2)), Float64(4.84), delta: Float64(0.000001))
        @Expect(smath.pow(Float64(2.2), Int64(-2)), Float64(0.206611), delta: Float64(0.000001))
        @Expect(smath.pow(Float64(1.938272896481110), Int64(3)), Float64(7.281900974836969), delta: Float64(1e10))
        @Expect(smath.pow(Float64(1.485705237242234), Int64(12)), Float64(115.662307247879724), delta: Float64(1e10))
        @Expect(smath.pow(Float64(2.642169920966885), Int64(4)), Float64(48.735225129632738), delta: Float64(1e10))
        @Expect(smath.pow(Float64(3.756661068691912), Int64(-5)), Float64(0.001336564522690), delta: Float64(1e10))
        @Expect(smath.pow(Float64(1.810577349498990), Int64(-9203446)), Float64(0.000000000000000))
        @Expect(smath.pow(Float64(4.515586779635886), Int64(1957481465)), inf64)
        @Expect(smath.pow(Float64(0.112416532406611), Int64(103775914)), Float64(0.000000000000000))
        @Expect(smath.pow(Float64(1.163717392657175), Int64(-2085801921)), Float64(0.000000000000000))
        @Expect(smath.pow(Float64(0.170173782467842), Int64(-2125917363)), inf64)

            // Scenario: Float64, Int64：一些特殊情况需要明确求幂表达式的值
        @Expect(smath.pow(Base, Int64(0.0)), Float64(1.0))
        @Expect(smath.pow(Float64(0.0), Int64(to_positive_Or_Negative(to_odd_Or_even(ExponentInt32, 1), 2))), inf64)
        @Expect(smath.pow(Float64(-0.0), Int64(to_positive_Or_Negative(to_odd_Or_even(ExponentInt32, 1), 2))), -inf64)
        @Expect(smath.pow(Float64(0.0), Int64(to_positive_Or_Negative(to_odd_Or_even(ExponentInt32, 2), 2))), inf64)
        @Expect(smath.pow(Float64(-0.0), Int64(to_positive_Or_Negative(to_odd_Or_even(ExponentInt32, 2), 2))), inf64)
        @Expect(smath.pow(Float64(0.0), Int64(to_positive_Or_Negative(to_odd_Or_even(ExponentInt32, 2), 1))), Float64(0.0))
        @Expect(smath.pow(Float64(-0.0), Int64(to_positive_Or_Negative(to_odd_Or_even(ExponentInt32, 2), 1))), Float64(0.0))
        @Expect(smath.pow(Float64(0.0), Int64(to_positive_Or_Negative(to_odd_Or_even(ExponentInt32, 1), 1))), Float64(0.0))
        @Expect(smath.pow(Float64(-0.0), Int64(to_positive_Or_Negative(to_odd_Or_even(ExponentInt32, 1), 1))), Float64(-0.0))
        @Expect(smath.pow(inf64, Int64(to_positive_Or_Negative(ExponentInt32, 1))), inf64)
        @Expect(smath.pow(-inf64, Int64(to_positive_Or_Negative(to_odd_Or_even(ExponentInt32, 1), 1))), -inf64)
        @Expect(smath.pow(-inf64, Int64(to_positive_Or_Negative(to_odd_Or_even(ExponentInt32, 2), 1))), inf64)
        @Expect(smath.pow(inf64, Int64(to_positive_Or_Negative(ExponentInt32, 2))), Float64(0.0))
        @Expect(smath.pow(-inf64, Int64(to_positive_Or_Negative(to_odd_Or_even(ExponentInt32, 1), 2))), Float64(-0.0))
        @Expect(smath.pow(-inf64, Int64(to_positive_Or_Negative(to_odd_Or_even(ExponentInt32, 2), 2))), Float64(0.0))

            // Scenario: Float64：一些特殊情况需要明确求幂表达式的值 x ** y = NaN
        @Expect(smath.pow(to_positive_Or_Negative(Base, 2), not_1(Exponent_smaller)).isNaN(), true)

            // Scenario: Float64,Float64：一些特殊情况需要明确求幂表达式的值 任意操作数的值为 NaN
        @Expect(smath.pow(Base, nan64).isNaN(), true)
        @Expect(smath.pow(Base, -nan64).isNaN(), true)
        @Expect(smath.pow(nan64, Exponent).isNaN(), true)
        @Expect(smath.pow(-nan64, Exponent).isNaN(), true)
        @Expect(smath.pow(nan64, nan64).isNaN(), true)
        @Expect(smath.pow(nan64, -nan64).isNaN(), true)
        @Expect(smath.pow(-nan64, nan64).isNaN(), true)
        @Expect(smath.pow(-nan64, -nan64).isNaN(), true)

            // Scenario: Float64,Int64：当左操作数的值为 NaN 时，无论右操作数取何值，求幂表达式的值均等于 NaN
        @Expect(smath.pow(Float64.NaN, ExponentInt64).isNaN(), true)
    }
}
