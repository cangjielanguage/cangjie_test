/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 * 
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 1
// EXEC:  %compiler %cmp_opt %f -o %output --test
// RUN-EXEC: %run %run_opt %output


import std.unittest.*
import std.unittest.testmacro.*

func sgnOf(o: Ordering): Int64 {
    if (o == Ordering.LT) { return -1 }
    if (o == Ordering.GT) { return 1 }
    return 0
}

func isgnOf(v: Int64): Int64 {
    if (v < 0) { return -1 }
    if (v > 0) { return 1 }
    return 0
}

func cmpOpI(a: Int64, b: Int64): Int64 {
    if (a < b) { return -1 }
    if (a > b) { return 1 }
    return 0
}

func cmpOpU(a: UInt64, b: UInt64): Int64 {
    if (a < b) { return -1 }
    if (a > b) { return 1 }
    return 0
}

func probeEx(fn: () -> Unit): String {
    try {
        fn()
        return "NO-THROW"
    } catch (e: Exception) {
        return "EX ${e.toString()}"
    } catch (e: Error) {
        return "ERR ${e.toString()}"
    }
}

func probeValS(fn: () -> String): String {
    try {
        return "OK ${fn()}"
    } catch (e: Exception) {
        return "EX ${e.toString()}"
    } catch (e: Error) {
        return "ERR ${e.toString()}"
    }
}

@Test
class TestJavaOracleSemantics {

    @TestCase
    func stringCompareContract(): Unit {
        let samples: Array<String> = ["", "a", "ab", "abc", "b", "A", "中", "中文", "ab中", "😀", "ab😀"]
        for (s in samples) {
            @Expect(s.compare(s), Ordering.EQ)
        }
        for (x in samples) {
            for (y in samples) {
                @Expect(sgnOf(x.compare(y)) == 0 - sgnOf(y.compare(x)), true)
                @Expect((x == y) == (x.compare(y) == Ordering.EQ), true)
            }
        }
        var transFail = 0
        for (x in samples) {
            for (y in samples) {
                for (z in samples) {
                    if (x.compare(y) == Ordering.LT && y.compare(z) == Ordering.LT && x.compare(z) != Ordering.LT) {
                        transFail += 1
                    }
                }
            }
        }
        @Expect(transFail, 0)
        @Expect("ab" < "abc", true)
        @Expect("abc" > "ab", true)
        @Expect("A" < "a", true)
    }

    @TestCase
    func stringCompareCodepointOrder(): Unit {
        let cps: Array<Rune> = [r'a'.next(-97), r'a', r'A', r'0', r'z', r'中', r'文', r'a'.next(0x1F600 - 97)]
        for (r1 in cps) {
            for (r2 in cps) {
                @Expect(sgnOf(r1.toString().compare(r2.toString())) == isgnOf(r1.position() - r2.position()), true)
            }
        }
        @Expect("😀" > "中", true)
    }

    @TestCase
    func stringRepeatContract(): Unit {
        @Expect("" * 3, "")
        @Expect("ab" * 0, "")
        @Expect("ab" * 1, "ab")
        @Expect("中" * 3, "中中中")
        @Expect(("中" * 3).size, 9)
        let samples: Array<String> = ["", "a", "ab", "abc", "中", "中文", "😀"]
        for (s in samples) {
            for (n in 1..5) {
                @Expect((s * n).size, s.size * n)
            }
        }
    }

    @TestCase
    func repeatZeroNegativePolicyLock(): Unit {
        @Expect(probeValS({ => "ab" * 0 }), "OK ")
        @Expect(probeEx({ => let _ = "ab" * -1 }).contains("IllegalArgumentException"), true)
        @Expect(probeEx({ => let _ = [1, 2, 3].repeat(0) }).contains("IllegalArgumentException"), true)
        @Expect(probeEx({ => let _ = [1, 2, 3].repeat(-1) }).contains("IllegalArgumentException"), true)
    }

    @TestCase
    func intDivideModuloJlsGrid(): Unit {
        var fail = 0
        for (a in -14..15) {
            if (a == 0) { continue }
            for (b in [-3, -1, 1, 3]) {
                let q = a / b
                let r = a % b
                if (q * b + r != a) { fail += 1 }
                if (r != 0 && !((r > 0 && a > 0) || (r < 0 && a < 0))) { fail += 1 }
                if (r != 0 && !((r < b && r > 0 - b) || (r > b && r < 0 - b))) { fail += 1 }
            }
        }
        @Expect(fail, 0)
    }

    @TestCase
    func optionAlgebraLaws(): Unit {
        @Expect(Some(5).map({ v: Int64 => v }), Some(5))
        @Expect(None<Int64>.map({ v: Int64 => v }), None<Int64>)
        @Expect(Some(5).filter({ v: Int64 => v > 0 }), Some(5))
        @Expect(Some(5).filter({ v: Int64 => v > 5 }), None<Int64>)
        @Expect(None<Int64>.filter({ v: Int64 => v > 0 }), None<Int64>)
        @Expect(Some("ab").map({ s: String => s.size }), Some(2))
        for (x in [2, 5]) {
            let left = Some(x).filter({ v: Int64 => v > 3 }).map({ v: Int64 => v * 2 })
            let right = Some(x).map({ v: Int64 => v * 2 }).filter({ v: Int64 => v > 6 })
            @Expect(left, right)
        }
        @Expect(Some(7).getOrThrow(), 7)
        @Expect(probeEx({ => let _ = None<Int64>.getOrThrow() }).contains("NoneValueException"), true)
    }

    @TestCase
    func runeAsciiFamilyExhaustive(): Unit {
        var famFail = 0
        var nUpper = 0
        var nLower = 0
        var nDigit = 0
        var nHex = 0
        for (i in 0..128) {
            let c = r'a'.next(i - 97)
            let letter = c.isAsciiLetter()
            let digit = c.isAsciiNumber()
            if (letter != (c.isAsciiUpperCase() || c.isAsciiLowerCase())) { famFail += 1 }
            if (letter && digit) { famFail += 1 }
            let hexOracle = digit || (i >= 65 && i <= 70) || (i >= 97 && i <= 102)
            if (c.isAsciiHex() != hexOracle) { famFail += 1 }
            if (c.isAsciiUpperCase()) { nUpper += 1 }
            if (c.isAsciiLowerCase()) { nLower += 1 }
            if (digit) { nDigit += 1 }
            if (hexOracle) { nHex += 1 }
        }
        @Expect(famFail, 0)
        @Expect(nUpper, 26)
        @Expect(nLower, 26)
        @Expect(nDigit, 10)
        @Expect(nHex, 22)
    }

    @TestCase
    func runeAsciiCaseLaws(): Unit {
        var caseFail = 0
        for (i in 0..128) {
            let c = r'a'.next(i - 97)
            let up = c.toAsciiUpperCase()
            let lo = c.toAsciiLowerCase()
            if (c.isAsciiLowerCase() && up != c.next(-32)) { caseFail += 1 }
            if (c.isAsciiUpperCase() && up != c) { caseFail += 1 }
            if (!c.isAsciiLetter() && up != c) { caseFail += 1 }
            if (c.isAsciiUpperCase() && lo != c.next(32)) { caseFail += 1 }
            if (c.isAsciiLowerCase() && lo != c) { caseFail += 1 }
            if (!c.isAsciiLetter() && lo != c) { caseFail += 1 }
        }
        @Expect(caseFail, 0)
    }

    @TestCase
    func stringBuilderComposeGrid(): Unit {
        var fail = 0
        let p1: Array<String> = ["", "a", "ab"]
        let p2: Array<String> = ["x", "中", "😀"]
        let p3: Array<String> = ["tail", ""]
        for (a in p1) {
            for (b in p2) {
                for (c in p3) {
                    let sb = StringBuilder()
                    sb.append(a)
                    sb.append(b)
                    sb.append(c)
                    let want = a + b + c
                    if (sb.toString() != want || sb.size != want.size) { fail += 1 }
                }
            }
        }
        @Expect(fail, 0)
        for (v in [Int64.Min, -1, 0, 1, Int64.Max]) {
            let sb = StringBuilder()
            sb.append(v)
            @Expect(sb.toString(), v.toString())
        }
        let sbS = StringBuilder("稳定")
        sbS.append(42)
        @Expect(sbS.toString(), "稳定42")
    }

    @TestCase
    func trimAsciiStripSetLock(): Unit {
        let trims: Array<String> = ["  x  ", "\tx\t", "a", "", "  中文  ", "\u{3000}x\u{3000}", "\u{1}a\u{1}", " \u{3000}x "]
        var lawFail = 0
        for (s in trims) {
            let t = s.trimAscii()
            if (t != t.trimAsciiEnd().trimAsciiStart()) { lawFail += 1 }
            if (t.size > 0) {
                let f = t.get(0)
                let l = t.get(t.size - 1)
                if (f.isSome() && (f.getOrThrow() == 32u8 || f.getOrThrow() == 9u8 || f.getOrThrow() == 10u8 || f.getOrThrow() == 13u8)) { lawFail += 1 }
                if (l.isSome() && (l.getOrThrow() == 32u8 || l.getOrThrow() == 9u8 || l.getOrThrow() == 10u8 || l.getOrThrow() == 13u8)) { lawFail += 1 }
            }
        }
        @Expect(lawFail, 0)
        @Expect(" 中 ".trimAscii(), "中")
        @Expect("\u{3000}x\u{3000}".trimAscii(), "\u{3000}x\u{3000}")
        @Expect("\u{1}a\u{1}".trimAscii() != "a", true)
        var stripSet = ""
        for (i in 1..33) {
            let c = r'a'.next(i - 97)
            let s = c.toString() + "a" + c.toString()
            if (s.trimAscii() == "a") { stripSet = stripSet + "u${i} " }
        }
        @Expect(stripSet, "u9 u10 u11 u12 u13 u32 ")
    }

    @TestCase
    func compareVsOperatorsGrid(): Unit {
        var fail = 0
        let i64s: Array<Int64> = [Int64.Min, -1, 0, 1, Int64.Max]
        for (a in i64s) {
            for (b in i64s) {
                let s1 = sgnOf(a.compare(b))
                if (s1 != cmpOpI(a, b)) { fail += 1 }
                if ((a == b) != (s1 == 0)) { fail += 1 }
                if ((a < b) != (s1 < 0)) { fail += 1 }
                if ((a > b) != (s1 > 0)) { fail += 1 }
                if (s1 != 0 - sgnOf(b.compare(a))) { fail += 1 }
            }
        }
        let u64s: Array<UInt64> = [0u64, 1u64, UInt64.Max]
        for (a in u64s) {
            for (b in u64s) {
                let s1 = sgnOf(a.compare(b))
                if (s1 != cmpOpU(a, b)) { fail += 1 }
                if ((a == b) != (s1 == 0)) { fail += 1 }
                if ((a < b) != (s1 < 0)) { fail += 1 }
                if ((a > b) != (s1 > 0)) { fail += 1 }
            }
        }
        @Expect(fail, 0)
    }

    @TestCase
    func arrayRepeatCloneLaws(): Unit {
        let base: Array<Int64> = [1, 2, 3]
        @Expect(base.repeat(2), [1, 2, 3, 1, 2, 3])
        @Expect(probeEx({ => let _ = base.repeat(0) }).contains("IllegalArgumentException"), true)
        @Expect(base.repeat(1), base)
        for (n in 1..5) {
            @Expect(base.repeat(n).size, n * base.size)
        }
        let a2: Array<Int64> = [7, 8, 9]
        let c2 = a2.clone()
        @Expect(c2, a2)
        c2[0] = 99
        @Expect(a2[0], 7)
        @Expect(c2[0], 99)
    }
}
