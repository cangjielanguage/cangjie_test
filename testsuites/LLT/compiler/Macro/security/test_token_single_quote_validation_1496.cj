// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: %n.expect.out
// EXEC: %compiler %cmp_opt %f -o %output
// EXEC: %run %run_opt %output > %n.%realOut 2>&1
// EXEC: %diff %n.expect.out %n.%realOut

// Guard for issue 1496: flipping the std.ast isSingleQuote flag must not let
// a STRING_LITERAL value escape its quoting context and inject code when the
// token stream is rendered. The setter stays permissive (never validates value
// content); tokenToString escapes the body for the target quote context, so
// the rendered source always re-lexes to exactly one string-family token.
// Incompatible kind/style combinations are still rejected by the setter.

import std.ast.*

main(): Int64 {
    var tok = Token(TokenKind.STRING_LITERAL, "x' ; let pwned = 1 ; let y = '")
    tok.isSingleQuote = true
    let rendered = Tokens([tok]).toString()
    let rt = cangjieLex(rendered)
    // Render-time escaping rewrites the raw body (each bare apostrophe becomes
    // \') while preserving the semantic value, so the re-lexed raw value is the
    // escape-consistent form, not the constructor input verbatim.
    if (rt.size != 1 || rt[0].kind != TokenKind.SINGLE_QUOTED_STRING_LITERAL ||
        rt[0].value != "x\\' ; let pwned = 1 ; let y = \\'") {
        println("SECURITY-VIOLATION: flipped flag value broke out of quoting context")
        println(rendered)
        return 1
    }
    // kind/style mismatch still rejected by the setter
    var singleKind = Token(TokenKind.SINGLE_QUOTED_STRING_LITERAL, "ok")
    try {
        singleKind.isSingleQuote = false
        println("SECURITY-VIOLATION: mismatched kind/style accepted")
        return 1
    } catch (e: IllegalArgumentException) {
        println("mismatched kind/style rejected")
    }
    // benign control: a valid value may be flipped to single-quoted style and
    // must re-lex as exactly one single-quoted string literal token
    var tok2 = Token(TokenKind.STRING_LITERAL, "hello")
    tok2.isSingleQuote = true
    let rt2 = cangjieLex(Tokens([tok2]).toString())
    if (rt2.size != 1 || rt2[0].kind != TokenKind.SINGLE_QUOTED_STRING_LITERAL ||
        rt2[0].value != "hello") {
        println("SECURITY-VIOLATION: benign control broke")
        return 1
    }
    // contrast control: an escaped apostrophe stays legal after the flip
    var tok3 = Token(TokenKind.STRING_LITERAL, "it\\'s")
    tok3.isSingleQuote = true
    let rt3 = cangjieLex(Tokens([tok3]).toString())
    if (rt3.size != 1 || rt3[0].kind != TokenKind.SINGLE_QUOTED_STRING_LITERAL) {
        println("SECURITY-VIOLATION: escaped control broke")
        return 1
    }
    // direct SINGLE_QUOTED_STRING_LITERAL construction follows the same
    // render-time escaping path as the flipped-flag case above
    let direct = Token(TokenKind.SINGLE_QUOTED_STRING_LITERAL, "x'; let pwned = 1; let y = '")
    let directRendered = Tokens([direct]).toString()
    let rtd = cangjieLex(directRendered)
    if (rtd.size != 1 || rtd[0].kind != TokenKind.SINGLE_QUOTED_STRING_LITERAL) {
        println("SECURITY-VIOLATION: direct single-quoted token broke quoting context")
        println(directRendered)
        return 1
    }
    let emptyDirect = Token(TokenKind.SINGLE_QUOTED_STRING_LITERAL, "")
    let rte = cangjieLex(Tokens([emptyDirect]).toString())
    if (rte.size != 1 || rte[0].kind != TokenKind.SINGLE_QUOTED_STRING_LITERAL) {
        println("SECURITY-VIOLATION: empty single-quoted token broke")
        return 1
    }
    println("SECURITY-OK")
    return 0
}
