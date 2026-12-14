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

import std.math.*
import std.math.numeric.*
import std.overflow.*
import std.random.*
import std.unittest.*
import std.unittest.testmacro.*

func p(body: () -> Unit): String {
    try {
        body()
        return "NO-THROW"
    } catch (e: Exception) {
        return "THROW ${e.toString()}"
    } catch (e: Error) {
        return "ERROR ${e.toString()}"
    }
}

@Test
class TestNumeric {
    @TestCase
    func arithDivSign(): Unit {
        let a = BigInt(12345)
        @Expect(a + BigInt(1), BigInt(12346))
        @Expect(a - BigInt(1), BigInt(12344))
        @Expect(a * BigInt(-2), BigInt(-24690))
        @Expect(a ** 3, BigInt(1881365963625))
        @Expect(BigInt(-7) / BigInt(2), BigInt(-3))
        @Expect(BigInt(-7) % BigInt(2), BigInt(-1))
        @Expect(BigInt(7) / BigInt(-2), BigInt(-3))
        @Expect(BigInt(7) % BigInt(-2), BigInt(1))
    }

    @TestCase
    func modPowInverse(): Unit {
        @Expect(BigInt(5).modPow(BigInt(0), m: BigInt(7)), BigInt(1))
        @Expect(BigInt(12345).modPow(BigInt(2), m: BigInt(100)), BigInt(25))
        @Expect(BigInt(3).modInverse(BigInt(7)), BigInt(5))
        @Expect(p({ => let _ = BigInt(3).modInverse(BigInt(6)) }).startsWith("THROW IllegalArgumentException"), true)
        @Expect(p({ => let _ = BigInt(2).modPow(BigInt(3), m: BigInt(0)) }).startsWith("THROW ArithmeticException"), true)
    }

    @TestCase
    func funcsBitsPrime(): Unit {
        let a = BigInt(12345)
        @Expect(gcd(a, BigInt(24)), BigInt(3))
        @Expect(lcm(a, BigInt(24)), BigInt(98760))
        @Expect(sqrt(a), BigInt(111))
        @Expect(trailingZeros(a), 0)
        @Expect(abs(-a), a)
        @Expect(BigInt(0b1010).setBit(4), BigInt(26))
        @Expect(BigInt(-1).flipBit(0), BigInt(-2))
        @Expect(BigInt(-2).testBit(0), false)
        @Expect(BigInt(7).isProbablePrime(20), true)
        @Expect(BigInt(0).isProbablePrime(20), false)
        @Expect(BigInt(-7).isProbablePrime(20), false)
    }

    @TestCase
    func parseGrammar(): Unit {
        @Expect(BigInt.parse("+42"), BigInt(42))
        @Expect(BigInt.parse("0x1f"), BigInt(31))
        @Expect(BigInt.parse("0b101"), BigInt(5))
        @Expect(BigInt.parse("0o17"), BigInt(15))
        @Expect(BigInt.parse("ff", radix: 16), BigInt(255))
        @Expect(BigInt.parse("zz", radix: 36), BigInt(1295))
        @Expect(p({ => let _ = BigInt.parse("") }).startsWith("THROW IllegalArgumentException"), true)
        @Expect(p({ => let _ = BigInt.parse(" 42") }).startsWith("THROW IllegalArgumentException"), true)
        @Expect(p({ => let _ = BigInt.parse("0x1f", radix: 16) }).startsWith("THROW IllegalArgumentException"), true)
        @Expect(p({ => let _ = BigInt.parse("101", radix: 1) }).startsWith("THROW IllegalArgumentException"), true)
    }

    @TestCase
    func overflowConvert(): Unit {
        let huge = BigInt.parse("99999999999999999999")
        @Expect(p({ => let _ = huge.toInt64() }).startsWith("THROW OverflowException"), true)
        @Expect(huge.toIntNative(overflowHandling: OverflowStrategy.Saturating), IntNative.Max)
        @Expect(huge.toIntNative(overflowHandling: OverflowStrategy.Wrapping), IntNative(7766279631452241919))
    }

    @TestCase
    func exactDecimal(): Unit {
        @Expect(Decimal.parse("0.1") + Decimal.parse("0.2"), Decimal.parse("0.3"))
        @Expect((Decimal.parse("1.50") * Decimal.parse("2.0")).toString(), "3.000")
        @Expect(Decimal.parse("1.5").scale, 1)
        @Expect(Decimal.parse("1.5").precision, 2)
        @Expect(Decimal(0.1).toString(), "0.1000000000000000055511151231257827021181583404541015625")
    }

    @TestCase
    func divisionSemantics(): Unit {
        @Expect((Decimal(1) / Decimal(3)).toString(), "0.3333333333333333333333333333333333")
        @Expect((Decimal(2) / Decimal(3)).toString(), "0.6666666666666666666666666666666667")
        let sig: String = "3" * 32 + "345"
        @Expect((Decimal.parse(sig) / Decimal.parse("1" + "0" * 35)).toString(), "0." + sig)
        @Expect(p({ => let _ = Decimal(1) / Decimal(0) }).startsWith("THROW ArithmeticException"), true)
        @Expect(p({ => let _ = BigInt(1) / BigInt(0) }).startsWith("THROW ArithmeticException"), true)
    }

    @TestCase
    func roundingMatrix(): Unit {
        let d = Decimal.parse("1234.5678")
        @Expect(Decimal(125).divWithPrecision(Decimal(1000), 2, roundingMode: RoundingMode.HalfUp).toString(), "0.13")
        @Expect(Decimal(125).divWithPrecision(Decimal(1000), 2, roundingMode: RoundingMode.HalfEven).toString(), "0.12")
        @Expect(d.reScale(6, roundingMode: RoundingMode.HalfEven).toString(), "1234.567800")
        @Expect(d.reScale(2, roundingMode: RoundingMode.HalfEven).toString(), "1234.57")
        @Expect(d.roundWithPrecision(3, roundingMode: RoundingMode.Up), Decimal(1240))
        @Expect(d.roundWithPrecision(3, roundingMode: RoundingMode.Down), Decimal(1230))
        @Expect(Decimal.parse("-1234.5678").roundWithPrecision(3, roundingMode: RoundingMode.Ceiling), Decimal(-1230))
        @Expect(Decimal.parse("-1234.5678").roundWithPrecision(3, roundingMode: RoundingMode.Floor), Decimal(-1240))
        @Expect(d.roundWithPrecision(0, roundingMode: RoundingMode.HalfEven).toString(), "1234.5678")
        @Expect(Decimal(1).divWithPrecision(Decimal(3), 0, roundingMode: RoundingMode.HalfEven).toString(), "0.3333333333333333333333333333333333")
    }

    @TestCase
    func scaleBlindEquality(): Unit {
        @Expect(Decimal.parse("2.0") == Decimal.parse("2.00"), true)
        @Expect(Decimal.parse("2.0").hashCode(), Decimal.parse("2.00").hashCode())
        @Expect(Decimal.parse("2.0").compare(Decimal.parse("2.00")), Ordering.EQ)
        let nz = Decimal.parse("-0")
        @Expect(nz.toString(), "0")
        @Expect(nz.sign, 0)
        @Expect(nz == Decimal.parse("0"), true)
        @Expect(Decimal.parse("1" + "0" * 30).toSciString(), "1.000000000000000000000000000000E30")
    }

    @TestCase
    func randomPrimeConvert(): Unit {
        let p1 = BigInt.randomProbablePrime(32, 20, rand: Random(42))
        let p2 = BigInt.randomProbablePrime(32, 20, rand: Random(42))
        @Expect(p1 == p2, true)
        @Expect(p1.isProbablePrime(20), true)
        @Expect(p1.bitLen, 32)
        @Expect(p({ => let _ = BigInt.randomProbablePrime(0, 20, rand: Random(1)) }).startsWith("THROW IllegalArgumentException"), true)
        @Expect(Decimal.parse("2.5").toBigInt(), BigInt(2))
        @Expect(Decimal.parse("-2.5").toBigInt(), BigInt(-2))
        @Expect(p({ => let _ = Decimal.parse("1e30").toInt64() }).startsWith("THROW OverflowException"), true)
        @Expect(Decimal.parse("1.5").shiftPoint(2).toString(), "0.015")
    }
}
