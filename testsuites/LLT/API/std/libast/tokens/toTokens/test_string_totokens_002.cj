/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// EXEC: %compiler %cmp_opt_chir2hlir %f -o %output
// EXEC: %run %run_opt %output %run_args

import std.ast.*

// String.toTokens() strips the quotes by slicing the array of characters, so its
// boundaries must be counted in characters. String.size counts UTF-8 bytes, which
// differs from the number of characters as soon as the string contains a
// multi-byte character. Each test below returns 0 when the result is as expected.

// Returns 0 if `s.toTokens()` is exactly one token with the expected kind and value.
func checkToTokens(s: String, kind: TokenKind, value: String): Int64 {
    let tokens = s.toTokens()
    if (tokens.size != 1) {
        return 1
    }
    let token = tokens[0]
    if (token.kind != kind || token.value != value) {
        return 1
    }
    return 0
}

// """\nabc""": ASCII only, bytes and characters are counted the same.
func testMultilineStringAscii(): Int64 {
    return checkToTokens("\"\"\"\nabc\"\"\"", TokenKind.MULTILINE_STRING, "abc")
}

// """\n你好""": "你好" is 2 characters but 6 bytes, the slice upper bound went out of bounds.
func testMultilineStringChinese(): Int64 {
    return checkToTokens("\"\"\"\n你好\"\"\"", TokenKind.MULTILINE_STRING, "你好")
}

// """\né""": "é" (U+00E9) is 1 character but 2 bytes. The wrong upper bound stayed
// in range here and the token value was é" instead of é.
func testMultilineStringTwoBytesChar(): Int64 {
    return checkToTokens("\"\"\"\n\u{E9}\"\"\"", TokenKind.MULTILINE_STRING, "\u{E9}")
}

// """\n😀""": "😀" (U+1F600) is 1 character but 4 bytes. As above, no exception was
// thrown and the token value had trailing quotes.
func testMultilineStringFourBytesChar(): Int64 {
    return checkToTokens("\"\"\"\n\u{1F600}\"\"\"", TokenKind.MULTILINE_STRING, "\u{1F600}")
}

// The indentation after the opening """\n is part of the token value.
func testMultilineStringIndentChinese(): Int64 {
    return checkToTokens("\"\"\"\n    你好\"\"\"", TokenKind.MULTILINE_STRING, "    你好")
}

func testMultilineStringAsciiChinese(): Int64 {
    return checkToTokens("\"\"\"\nhello 世界\"\"\"", TokenKind.MULTILINE_STRING, "hello 世界")
}

// #"abc"#: ASCII only, bytes and characters are counted the same.
func testRawStringAscii(): Int64 {
    return checkToTokens("#\"abc\"#", TokenKind.MULTILINE_RAW_STRING, "abc")
}

// #"你好"#: the raw string branch sliced the character array by the byte count too.
func testRawStringChinese(): Int64 {
    return checkToTokens("#\"你好\"#", TokenKind.MULTILINE_RAW_STRING, "你好")
}

// #"é"#: the wrong upper bound stayed in range and the token value was é".
func testRawStringTwoBytesChar(): Int64 {
    return checkToTokens("#\"\u{E9}\"#", TokenKind.MULTILINE_RAW_STRING, "\u{E9}")
}

func testRawStringTwoDelimitersChinese(): Int64 {
    return checkToTokens("##\"你好\"##", TokenKind.MULTILINE_RAW_STRING, "你好")
}

// "你好": the single line string branch already counted characters.
func testStringLiteralChinese(): Int64 {
    return checkToTokens("\"你好\"", TokenKind.STRING_LITERAL, "你好")
}

// The number of '#' delimiters is recorded on the token.
func testRawStringDelimiterNumChinese(): Int64 {
    let one = "#\"你好\"#".toTokens()
    let two = "##\"你好\"##".toTokens()
    if (one.size != 1 || two.size != 1) {
        return 1
    }
    if (one[0].delimiterNum != 1 || two[0].delimiterNum != 2) {
        return 1
    }
    return 0
}

main(): Int64 {
    var ret = 0
    ret = testMultilineStringAscii() + ret
    ret = testMultilineStringChinese() + ret
    ret = testMultilineStringTwoBytesChar() + ret
    ret = testMultilineStringFourBytesChar() + ret
    ret = testMultilineStringIndentChinese() + ret
    ret = testMultilineStringAsciiChinese() + ret
    ret = testRawStringAscii() + ret
    ret = testRawStringChinese() + ret
    ret = testRawStringTwoBytesChar() + ret
    ret = testRawStringTwoDelimitersChinese() + ret
    ret = testStringLiteralChinese() + ret
    ret = testRawStringDelimiterNumChinese() + ret
    return ret
}
