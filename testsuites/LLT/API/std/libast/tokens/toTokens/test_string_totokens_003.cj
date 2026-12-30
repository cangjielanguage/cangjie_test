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

// The opening line break of a multiline string literal is "\n" or "\r\n". Either way it
// belongs to the quotes and is not part of the token value, as the lexer produces it.
// Each test below returns 0 when the result is as expected.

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

// """\nabc""": the opening line break is "\n".
func testMultilineStringLf(): Int64 {
    return checkToTokens("\"\"\"\nabc\"\"\"", TokenKind.MULTILINE_STRING, "abc")
}

// """\r\nabc""": the opening line break is "\r\n". Only one quote used to be removed
// from each end, leaving the value ""\r\nabc"".
func testMultilineStringCrlf(): Int64 {
    return checkToTokens("\"\"\"\r\nabc\"\"\"", TokenKind.MULTILINE_STRING, "abc")
}

func testMultilineStringCrlfChinese(): Int64 {
    return checkToTokens("\"\"\"\r\n你好\"\"\"", TokenKind.MULTILINE_STRING, "你好")
}

// The indentation after the opening line break is part of the token value.
func testMultilineStringCrlfIndent(): Int64 {
    return checkToTokens("\"\"\"\r\n    abc\"\"\"", TokenKind.MULTILINE_STRING, "    abc")
}

// """\r\n""": the string has no content.
func testMultilineStringCrlfEmpty(): Int64 {
    return checkToTokens("\"\"\"\r\n\"\"\"", TokenKind.MULTILINE_STRING, "")
}

// A line break right before the closing quotes is part of the token value.
func testMultilineStringCrlfClosingLineBreak(): Int64 {
    return checkToTokens("\"\"\"\r\nabc\r\n\"\"\"", TokenKind.MULTILINE_STRING, "abc\r\n")
}

func testMultilineStringLfClosingLineBreak(): Int64 {
    return checkToTokens("\"\"\"\nabc\n\"\"\"", TokenKind.MULTILINE_STRING, "abc\n")
}

// The lexer produces the same token for the same text.
func testMultilineStringCrlfMatchesLexer(): Int64 {
    let text = "\"\"\"\r\n你好\"\"\""
    let lexed = cangjieLex(text)
    if (lexed.size != 1) {
        return 1
    }
    return checkToTokens(text, lexed[0].kind, lexed[0].value)
}

// The text rendered from the tokens is again a multiline string literal with the same content.
func testMultilineStringCrlfRoundTrip(): Int64 {
    let rendered = "\"\"\"\r\n你好\"\"\"".toTokens().toString()
    let lexed = cangjieLex(rendered)
    if (lexed.size != 1) {
        return 1
    }
    if (lexed[0].kind != TokenKind.MULTILINE_STRING || lexed[0].value != "你好") {
        return 1
    }
    return 0
}

main(): Int64 {
    var ret = 0
    ret = testMultilineStringLf() + ret
    ret = testMultilineStringCrlf() + ret
    ret = testMultilineStringCrlfChinese() + ret
    ret = testMultilineStringCrlfIndent() + ret
    ret = testMultilineStringCrlfEmpty() + ret
    ret = testMultilineStringCrlfClosingLineBreak() + ret
    ret = testMultilineStringLfClosingLineBreak() + ret
    ret = testMultilineStringCrlfMatchesLexer() + ret
    ret = testMultilineStringCrlfRoundTrip() + ret
    return ret
}
