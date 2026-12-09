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

@Test
class TestStringEdgeMatrix {
    @TestCase
    func checkUtf8ValidMatrix(): Unit {
        @Expect(String.checkUtf8Encoding([0x41u8]), true)
        @Expect(String.checkUtf8Encoding([0xE4u8, 0xB8u8, 0xADu8]), true)
        @Expect(String.checkUtf8Encoding([0xF0u8, 0x9Fu8, 0x98u8, 0x80u8]), true)
    }

    @TestCase
    func checkUtf8InvalidMatrix(): Unit {
        @Expect(String.checkUtf8Encoding([0x80u8]), false)
        @Expect(String.checkUtf8Encoding([0xC0u8, 0x80u8]), false)
        @Expect(String.checkUtf8Encoding([0xEDu8, 0xA0u8, 0x80u8]), false)
        @Expect(String.checkUtf8Encoding([0xF4u8, 0x90u8, 0x80u8, 0x80u8]), false)
        @Expect(String.checkUtf8Encoding([0xC3u8]), false)
    }

    @TestCase
    func fromUtf8InvalidThrowsAndRoundtrip(): Unit {
        @AssertThrows[IllegalArgumentException](String.fromUtf8([0x80u8]))
        @Expect(String.fromUtf8("中文a".toArray()), "中文a")
        @Expect(String.fromUtf8([0xE4u8, 0xB8u8, 0xADu8]), "中")
    }

    @TestCase
    func countNonOverlappingSemantics(): Unit {
        @Expect("abcabc".count("abc"), 2)
        @Expect("aaa".count("aa"), 1)
        @Expect("abc".count(""), 4)
    }

    @TestCase
    func replaceBasicAndMissing(): Unit {
        @Expect("aaa".replace("aa", "b"), "ba")
        @Expect("abc".replace("zz", "q"), "abc")
    }

    @TestCase
    func splitKeepsInternalEmpties(): Unit {
        @Expect("a,,b".split(",").size, 3)
        @Expect("a,,b".split(",", removeEmpty: true).size, 2)
    }

    @TestCase
    func splitEmptyInputReturnsOneEmptyString(): Unit {
        @Expect("".split(",").size, 1)
    }

    @TestCase
    func lazySplitIteratesAll(): Unit {
        var n = 0
        let it = "a,b,c".lazySplit(",")
        while (let Some(_) <- it.next()) { n += 1 }
        @Expect(n, 3)
    }

    @TestCase
    func padStartAndEnd(): Unit {
        @Expect("a".padStart(3), "  a")
        @Expect("a".padStart(3, padding: "0"), "00a")
        @Expect("abc".padStart(2), "abc")
        @Expect("a".padEnd(3, padding: "."), "a..")
    }

    @TestCase
    func padStartNegativeThrows(): Unit {
        @AssertThrows[IllegalArgumentException]("a".padStart(-1))
    }

    @TestCase
    func mulRepeatAndZero(): Unit {
        @Expect("ab" * 3, "ababab")
        @Expect("ab" * 0, "")
    }

    @TestCase
    func mulNegativeAndOverflowThrows(): Unit {
        @AssertThrows[IllegalArgumentException]("ab" * -1)
        @AssertThrows[IllegalArgumentException]("ab" * 9223372036854775807)
    }

    @TestCase
    func removePrefixSuffixMissingNoOp(): Unit {
        @Expect("file.txt".removePrefix("file"), ".txt")
        @Expect("file.txt".removePrefix("zzz"), "file.txt")
        @Expect("abc".removePrefix(""), "abc")
        @Expect("file.txt".removeSuffix(".txt2"), "file.txt")
    }

    @TestCase
    func asciiFamily(): Unit {
        @Expect("ABC中文".toAsciiLower(), "abc中文")
        @Expect("ABC".equalsIgnoreAsciiCase("abc"), true)
        @Expect("中文".isAscii(), false)
        @Expect("abc".isAscii(), true)
        @Expect(" \t\n".isAsciiBlank(), true)
        @Expect("".isAsciiBlank(), true)
        @Expect("中文".isAsciiBlank(), false)
    }

    @TestCase
    func trimAsciiFamily(): Unit {
        @Expect(" \t a b \r\n".trimAscii(), "a b")
        @Expect("ababX".trimStart("ab"), "X")
        @Expect("a b  ".trimEnd({ c => c.toString() == " " }), "a b")
    }

    @TestCase
    func compareAndSearch(): Unit {
        @Expect("a".compare("b") == Ordering.LT, true)
        @Expect("b".compare("a") == Ordering.GT, true)
        @Expect("a".compare("a") == Ordering.EQ, true)
        @Expect("hello".contains("ell"), true)
        @Expect("hello".indexOf(108u8), Some(2))
        @Expect("hello".indexOf("zz").isNone(), true)
        @Expect("abab".lastIndexOf("ab"), Some(2))
        @Expect("abc".indexOf("a", 10).isNone(), true)
    }

    @TestCase
    func linesAndRunes(): Unit {
        var n = 0
        let it = "a\nb".lines()
        while (let Some(_) <- it.next()) { n += 1 }
        @Expect(n, 2)
        @Expect("中文".runes().next().getOrThrow().toString(), "中")
    }

    @TestCase
    func joinAndEmpty(): Unit {
        @Expect(String.join(["a", "b", "c"], delimiter: "-"), "a-b-c")
        @Expect(String.join([]), "")
        @Expect(String.join(["x"], delimiter: "-"), "x")
        @Expect(String.empty.isEmpty(), true)
    }

    @TestCase
    func hashCodeEqualsContract(): Unit {
        let s1 = "hash-me"
        let s2 = "hash-" + "me"
        @Expect(s1 == s2, true)
        @Expect(s1.hashCode() == s2.hashCode(), true)
    }
}
