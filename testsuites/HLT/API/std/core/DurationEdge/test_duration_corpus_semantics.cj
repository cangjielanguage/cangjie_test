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

func probeS(body: () -> Duration): String {
    try {
        return "OK ${body().toString()}"
    } catch (e: Exception) {
        return "THROW ${e.toString()}"
    } catch (e: Error) {
        return "ERROR ${e.toString()}"
    }
}

func probeI(body: () -> Int64): String {
    try {
        return "OK ${body()}"
    } catch (e: Exception) {
        return "THROW ${e.toString()}"
    } catch (e: Error) {
        return "ERROR ${e.toString()}"
    }
}

var rngState: Int64 = 0x2545F4914F6CDD1D
func nextRand(): Int64 {
    rngState = rngState ^ (rngState << 13)
    rngState = rngState ^ (rngState >> 7)
    rngState = rngState ^ (rngState << 17)
    return rngState
}

func dsec(sec: Int64, ns: Int64): Duration {
    return Duration.second * sec + Duration.nanosecond * ns
}

@Test
class TestDurationCorpusSemantics {
    @TestCase
    func checkedOverflowFamily(): Unit {
        let dm = Duration.Max
        let dn = Duration.Min
        @Expect(probeS({ => dm + Duration.nanosecond }).startsWith("THROW"), true)
        @Expect(probeS({ => dn - Duration.nanosecond }).startsWith("THROW"), true)
        @Expect(probeS({ => dm * 2 }).startsWith("THROW"), true)
        @Expect(probeS({ => dm / 0.5 }).startsWith("THROW"), true)
        @Expect(probeS({ => dn.abs() }).startsWith("THROW"), true)
        @Expect(probeS({ => Duration.Max + Duration.nanosecond }).startsWith("THROW"), true)
        @Expect(probeS({ => dm * -1 }).startsWith("OK"), true)
        @Expect(probeI({ => (dm * -1).toSeconds() }).contains("-9223372036854775807"), true)
    }

    @TestCase
    func conversionTruncation(): Unit {
        let d = Duration.hour * 25 + Duration.minute * 61
        @Expect(d.toDays(), 1)
        @Expect(d.toSeconds(), 93660)
        @Expect(d.toMilliseconds(), 93660000)
        @Expect(d.toMicroseconds(), 93660000000)
        @Expect(d.toNanoseconds(), 93660000000000)
        @Expect(Duration.day.toDays(), 1)
        @Expect(Duration.millisecond.toSeconds(), 0)
        @Expect(Duration.millisecond.toMicroseconds(), 1000)
        @Expect(Duration.nanosecond.toNanoseconds(), 1)
        let neg = Duration.Zero - Duration.second
        @Expect(neg.toSeconds(), -1)
        @Expect(neg.toDays(), 0)
        let frac = Duration.millisecond * 1500
        @Expect(frac.toSeconds(), 1)
        @Expect(frac.toMilliseconds(), 1500)
        @Expect(Duration.Min.toSeconds(), -0x8000_0000_0000_0000)
    }

    @TestCase
    func divSemantics(): Unit {
        let neg3sDiv2 = (Duration.second * -3) / 2
        @Expect(neg3sDiv2.toMicroseconds(), -1_500_000)
        @Expect(neg3sDiv2.toString(), "-1s500ms")
        @Expect(Duration.second * 3 / (Duration.second * 3 / 2), 2.0)
        @Expect(Duration.nanosecond / Duration.second, 1.0e-9)
        let d1n = Duration.nanosecond
        @Expect(probeS({ => d1n / 0 }).startsWith("THROW IllegalArgumentException"), true)
        @Expect(probeS({ => Duration.second / 0.0 }).startsWith("THROW IllegalArgumentException"), true)
    }

    @TestCase
    func mulRounding(): Unit {
        @Expect(Duration.second * 0.5 == Duration.millisecond * 500, true)
        @Expect(Duration.nanosecond * 0.5 == Duration.Zero, true)
        @Expect(Duration.nanosecond * 1.0e9 == Duration.second, true)
        @Expect(probeS({ => Duration.second * 1.0e19 }).startsWith("THROW"), true)
        @Expect(Duration.second * -3 == Duration.Zero - Duration.second * 3, true)
    }

    @TestCase
    func toNanosecondsOverflow(): Unit {
        let dm = Duration.Max
        let dn = Duration.Min
        @Expect(probeI({ => dm.toNanoseconds() }).startsWith("THROW ArithmeticException"), true)
        @Expect(probeI({ => dn.toNanoseconds() }).startsWith("THROW ArithmeticException"), true)
    }

    @TestCase
    func algebraLaws(): Unit {
        var lawFail = 0
        for (_ in 0..200) {
            let s1 = nextRand() % 1_000_000_000_000
            let s2 = nextRand() % 1_000_000_000_000
            let n1 = nextRand() % 1_000_000_000
            let n2 = nextRand() % 1_000_000_000
            let a = dsec(s1, n1)
            let b = dsec(s2, n2)
            if (!(a + Duration.Zero == a)) { lawFail++ }
            if (!(a - a == Duration.Zero)) { lawFail++ }
            if (!(a + b == b + a)) { lawFail++ }
            if (!((a + b) - b == a)) { lawFail++ }
            let d1 = a - b
            let d2 = b - a
            if (!(d1 == Duration.Zero - d2)) { lawFail++ }
            let c1 = a.compare(b)
            let c2 = b.compare(a)
            if (!((c1 == Ordering.LT && c2 == Ordering.GT) || (c1 == Ordering.GT && c2 == Ordering.LT) || (c1 == Ordering.EQ && c2 == Ordering.EQ))) { lawFail++ }
            if (!(d1.abs() == d2.abs())) { lawFail++ }
        }
        @Expect(lawFail, 0)
    }

    @TestCase
    func toStringLocks(): Unit {
        @Expect(Duration.Zero.toString(), "0s")
        @Expect(Duration.second.toString(), "1s")
        @Expect((Duration.second * 3 / 2).toString(), "1s500ms")
        @Expect((Duration.Zero - Duration.second * 3 / 2).toString(), "-1s500ms")
        @Expect(Duration.millisecond.toString(), "1ms")
        @Expect((Duration.minute * 2 + Duration.second * 3).toString(), "2m3s")
    }
}
