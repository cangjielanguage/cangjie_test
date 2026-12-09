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

func drainSep(it: Iterator<String>): String {
    return it.fold("", { acc, v => acc + "[${v}]" })
}

@Test
class TestStringPadLazySplit {

    @TestCase
    func lazySplitMaxSplitsDocBoundaries(): Unit {
        @Expect("a,b,c".lazySplit(",", 0).count(), 0)
        @Expect(drainSep("a,b,c".lazySplit(",", 1)), "[a,b,c]")
        @Expect(drainSep("a,b,c".lazySplit(",", -1)), "[a][b][c]")
        @Expect(drainSep("a,b,c".lazySplit(",", 10)), "[a][b][c]")
    }

    @TestCase
    func lazySplitKeepsRemainderInLastPiece(): Unit {
        @Expect(drainSep("a,b,c".lazySplit(",", 2)), "[a][b,c]")
        @Expect("a,b,c".split(",", 2, removeEmpty: false), ["a", "b,c"])
    }

    @TestCase
    func lazySplitBasics(): Unit {
        @Expect(drainSep("I like Cangjie".lazySplit(" ")), "[I][like][Cangjie]")
        @Expect(drainSep("abc".lazySplit(",")), "[abc]")
        @Expect(drainSep("abc".lazySplit("")), "[a][b][c]")
        @Expect(drainSep("a,,b".lazySplit(",", removeEmpty: true)), "[a][b]")
    }


    @TestCase
    func padStartDocExamples(): Unit {
        @Expect("Hello".padStart(10, padding: "-"), "-----Hello")
        @Expect("World".padStart(10), "     World")
        @Expect("Hello".padStart(3, padding: "-"), "Hello")
        @Expect("Hello".padStart(0), "Hello")
        @Expect("Hello".padEnd(8, padding: "*"), "Hello***")
        @Expect("Hello".padEnd(2), "Hello")
    }

    @TestCase
    func padWidthCountsBytes(): Unit {
        @Expect("中".padStart(3, padding: "-"), "中")
        @Expect("中".padEnd(3, padding: "-"), "中")
        @Expect("42".padStart(5, padding: "0"), "00042")
    }

    @TestCase
    func padNoSignAwareness(): Unit {
        @Expect("-42".padStart(5, padding: "0"), "00-42")
        @Expect("+42".padStart(6, padding: "0"), "000+42")
    }

    @TestCase
    func padMultiCharPaddingFills(): Unit {
        @Expect("x".padStart(5, padding: ".."), "....x")
        @Expect("x".padEnd(5, padding: ".."), "x....")
    }

    @TestCase
    func padInvalidArgsThrow(): Unit {
        @AssertThrows[IllegalArgumentException]({ let _ = "Hello".padStart(-1) })
        @AssertThrows[IllegalArgumentException]({ let _ = "x".padStart(3, padding: "") })
        @AssertThrows[IllegalArgumentException]({ let _ = "x".padEnd(-2, padding: "-") })
    }


    @TestCase
    func toAsciiTitleDocExamples(): Unit {
        @Expect("hello world".toAsciiTitle(), "Hello World")
        @Expect("CANGJIE programming".toAsciiTitle(), "Cangjie Programming")
        @Expect("123abc456".toAsciiTitle(), "123Abc456")
        @Expect("中文world".toAsciiTitle(), "中文World")
    }

    @TestCase
    func toAsciiTitlePythonConsistency(): Unit {
        @Expect("ABC".toAsciiTitle(), "Abc")
        @Expect("abc-def".toAsciiTitle(), "Abc-Def")
        @Expect("don't stop".toAsciiTitle(), "Don'T Stop")
        @Expect("abc_def".toAsciiTitle(), "Abc_Def")
        @Expect(" aBc dEf ".toAsciiTitle(), " Abc Def ")
        @Expect("abc123def".toAsciiTitle(), "Abc123Def")
        @Expect("a".toAsciiTitle(), "A")
        @Expect("".toAsciiTitle(), "")
    }


    @TestCase
    func linesVariants(): Unit {
        @Expect(drainSep("a\nb".lines()), "[a][b]")
        @Expect(drainSep("a\r\nb".lines()), "[a][b]")
        @Expect(drainSep("a\r\nb\nc".lines()), "[a][b][c]")
        @Expect(drainSep("a\rb".lines()), "[a][b]")
        @Expect(drainSep("a\n".lines()), "[a]")
        @Expect(drainSep("\n".lines()), "[]")
        @Expect(drainSep("".lines()), "")
    }


    @TestCase
    func repeatBoundaries(): Unit {
        @Expect("Hello" * 3, "HelloHelloHello")
        @Expect("Hello" * 0, "")
        @Expect("Hello" * 1, "Hello")
        @Expect("" * 5, "")
        @AssertThrows[IllegalArgumentException]({ let _ = "ab" * -1 })
        @AssertThrows[IllegalArgumentException]({ let _ = "ab" * 2147483648 })
    }


    @TestCase
    func removePrefixSuffixLiteral(): Unit {
        @Expect("test123".removePrefix("test"), "123")
        @Expect("test123".removePrefix("xxxx"), "test123")
        @Expect("abc".removePrefix(""), "abc")
        @Expect("test123".removeSuffix("123"), "test")
        @Expect("test123".removeSuffix("xyz"), "test123")
        @Expect("abc".removeSuffix("abc"), "")
        @Expect("ababXabab".trimStart("ab"), "Xabab")
        @Expect("ababXabab".trimEnd("ab"), "ababX")
    }


    @TestCase
    func replaceEdgeFamily(): Unit {
        @Expect("abc".replace("b", ""), "ac")
        @Expect("aaa".replace("aa", "b"), "ba")
        @Expect("ab".replace("", "-"), "-a-b-")
        @Expect("".replace("", "-"), "-")
        @Expect("".replace("", ""), "")
        @Expect("abc".replace("zz", "q"), "abc")
        @Expect("中文x中文".replace("中文", "Z"), "ZxZ")
    }
}
