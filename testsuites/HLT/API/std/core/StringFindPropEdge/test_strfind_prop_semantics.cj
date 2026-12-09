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


import std.convert.*
import std.unittest.*
import std.unittest.testmacro.*

var lcgState: Int64 = 20261208

func rnd(): Int64 {
    lcgState = (lcgState * 1103515245 + 12345) % 2147483648
    return lcgState
}

let alpha = "ab中😀x0,|".toRuneArray()

func rndStr(maxLen: Int64): String {
    let len = rnd() % (maxLen + 1)
    var acc = ""
    var k = 0
    while (k < len) {
        acc = acc + alpha[rnd() % alpha.size].toString()
        k += 1
    }
    return acc
}

func byteAt(s: String, i: Int64): UInt8 {
    let g = s.get(i)
    if (g.isSome()) { return g.getOrThrow() }
    return 0u8
}

func matchAt(s: String, pat: String, at: Int64): Bool {
    let m = pat.size
    if (at + m > s.size) { return false }
    var j = 0
    while (j < m) {
        if (byteAt(s, at + j) != byteAt(pat, j)) { return false }
        j += 1
    }
    return true
}

func naiveSplit(s: String, sep: String): Array<String> {
    let n = s.size
    let m = sep.size
    var cnt = 1
    var i = 0
    while (i <= n - m) {
        if (matchAt(s, sep, i)) { cnt += 1; i += m } else { i += 1 }
    }
    let parts = Array<String>(cnt, { _ => "" })
    var idx = 0
    var start = 0
    i = 0
    while (i <= n - m) {
        if (matchAt(s, sep, i)) {
            parts[idx] = s[start..i]
            idx += 1
            i += m
            start = i
        } else { i += 1 }
    }
    parts[idx] = s[start..n]
    return parts
}

func naiveFind(s: String, pat: String): Int64 {
    let n = s.size
    let m = pat.size
    if (m == 0) { return 0 }
    if (m > n) { return -1 }
    var i = 0
    while (i <= n - m) {
        if (matchAt(s, pat, i)) { return i }
        i += 1
    }
    return -1
}

func naiveFindLast(s: String, pat: String): Int64 {
    let n = s.size
    let m = pat.size
    if (m == 0) { return n }
    if (m > n) { return -1 }
    var i = n - m
    while (i >= 0) {
        if (matchAt(s, pat, i)) { return i }
        i -= 1
    }
    return -1
}

let dig = "0123456789abcdefghijklmnopqrstuvwxyz".toRuneArray()

func enc(v0: Int64, r: Int64): String {
    if (v0 == 0) { return "0" }
    var acc = ""
    var v = v0
    while (v > 0) {
        acc = dig[v % r].toString() + acc
        v = v / r
    }
    return acc
}

func encSigned(v: Int64, r: Int64): String {
    if (v < 0) { return "-" + enc(0 - v, r) }
    return enc(v, r)
}

func parseOk(s: String): Bool {
    try {
        let _ = Int64.parse(s)
        return true
    } catch (e: Exception) {
        return false
    }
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

@Test
class TestStrFindPropSemantics {

    @TestCase
    func splitSemanticsD13Locks(): Unit {
        @Expect("a,b,,".split(","), ["a", "b", "", ""])
        @Expect("a,,b".split(","), ["a", "", "b"])
        @Expect(",a,b".split(","), ["", "a", "b"])
        @Expect("a中b".split(""), ["a", "中", "b"])        // 空 sep 按 Rune 切分（Java/Go 一致）
        @Expect("abc".split("|"), ["abc"])                  // sep 不存在 → [s]
        @Expect("a,b,,".split(",", removeEmpty: true), ["a", "b"])
        @Expect("abc".indexOf(""), Some(0))                 // 空子串契约（Java/Go 一致锚）
        @Expect("abc".lastIndexOf(""), Some(3))
    }

    @TestCase
    func splitModelDifferential(): Unit {
        let seps: Array<String> = [",", "|", "ab", "中", "😀"]
        var fail = 0
        var cases = 0
        for (k in 0..40) {
            let s = rndStr(12)
            if (s.size == 0) { continue }
            for (sep in seps) {
                cases += 1
                if (s.split(sep) != naiveSplit(s, sep)) { fail += 1 }
            }
        }
        @Expect(fail, 0)
        @Expect(cases > 150, true)
    }

    @TestCase
    func findModelDifferential(): Unit {
        let needles: Array<String> = ["a", "b", "ab", "中", "😀", "0", "x", "ax", "|", "ab中", "", "zzz"]
        var fail = 0
        var cases = 0
        for (k in 0..30) {
            let s = rndStr(12)
            for (sub in needles) {
                cases += 1
                let gi = s.indexOf(sub)
                let wi = naiveFind(s, sub)
                let gl = s.lastIndexOf(sub)
                let wl = naiveFindLast(s, sub)
                if (gi.isSome() != (wi >= 0)) { fail += 1 }
                else if (gi.isSome() && gi.getOrThrow() != wi) { fail += 1 }
                if (gl.isSome() != (wl >= 0)) { fail += 1 }
                else if (gl.isSome() && gl.getOrThrow() != wl) { fail += 1 }
            }
        }
        @Expect(fail, 0)
        @Expect(cases > 300, true)
    }

    @TestCase
    func parseToStringRoundtrip(): Unit {
        var fail = 0
        for (v in [0, 1, -1, 42, -42, 1000000, -999999, Int64.Max, Int64.Min]) {
            if (Int64.parse(v.toString()) != v) { fail += 1 }
        }
        for (k in 0..200) {
            let v = rnd() * 73856093 - 461845907
            if (Int64.parse(v.toString()) != v) { fail += 1 }
        }
        @Expect(fail, 0)
    }

    @TestCase
    func radixEncoderDifferential(): Unit {
        var fail = 0
        let radices: Array<Int64> = [2, 8, 16, 32, 36]
        let radixVals: Array<Int64> = [0, 1, 2, 15, 16, 255, -255, 65535, -65535, Int64.Max, -Int64.Max]
        for (r in radices) {
            for (v in radixVals) {
                let encStr = encSigned(v, r)
                if (Int64.parse(encStr, radix: r) != v) { fail += 1 }
            }
            for (k in 0..40) {
                let v = rnd() % 1000000 - 500000
                if (Int64.parse(encSigned(v, r), radix: r) != v) { fail += 1 }
            }
        }
        @Expect(fail, 0)
    }

    @TestCase
    func tryParseMirrorLaw(): Unit {
        let grammar: Array<String> = ["42", "-42", "+42", "0x10", "0b101", "0o17", "1_000", "0755", "12a", "",
            "  42", "42  ", "-", "--1", "0", "00", "1__0", "_1", "1_", "zz", "0x", "9223372036854775807",
            "9223372036854775808", "-9223372036854775808", "-9223372036854775809"]
        for (s in grammar) {
            @Expect(Int64.tryParse(s).isSome(), parseOk(s))
        }
    }

    @TestCase
    func parseGrammarAnchors(): Unit {
        @Expect(Int64.parse("0b101"), 5)
        @Expect(Int64.parse("0o17"), 15)
        @Expect(Int64.parse("0X10"), 16)
        @Expect(Int64.parse("-0x10"), -16)
        @Expect(Int64.parse("0755"), 755)                    // 前导零=十进制（Go base0 八进制——分歧锁）
        @Expect(Int64.parse("1_000"), 1000)
        @Expect(probeEx({ => let _ = Int64.parse("_100") }).contains("IllegalArgumentException"), true)
        @Expect(Int64.parse("zz", radix: 36), 1295)
        @Expect(Int64.parse("0x1_f"), 31)
    }
}
