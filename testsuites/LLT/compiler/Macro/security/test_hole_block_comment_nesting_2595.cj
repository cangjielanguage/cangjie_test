// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: %n.expect.out
// EXEC: %compiler %cmp_opt %f -o %output
// EXEC: %run %run_opt %output > %n.%realOut 2>&1
// EXEC: %diff %n.expect.out %n.%realOut

// Guard for cangjie_runtime issue 2595: the render-time mirror of the
// interpolation-hole scanner treated a block comment inside `${...}` as flat
// and ended it at the first `*/`, while the real lexer (ScanMultiLineComment)
// nests block comments and rejects a line break inside them for single-line
// strings. Both directions are guarded here:
//  - forged bodies (`forged*`) the real lexer never accepts as a closed hole
//    must not render verbatim; with the flat scan the mirror believed the hole
//    was closed early, the quote that followed closed the string literal and
//    the remaining text re-lexed as code;
//  - legitimately nested comments (`legit*`) must round-trip verbatim; with
//    the flat scan the mirror skipped past the real closing `}` whenever the
//    text between the first inner `*/` and the real closing `*/` contained a
//    quote or a brace, and over-escaped the interpolation into literal text.
// STRING_LITERAL (single-line hole) and MULTILINE_STRING (line breaks allowed)
// share skipInterpolationHole/skipHoleBlockComment, so both paths are covered.
//
// Line-break guard (review follow-up): the real lexer only treats `\n` and
// `\r\n` as line terminators (Utils::GetLineTerminatorLength); a lone `\r` is
// an ordinary character inside block comments, hole text, nested strings and
// plain string bodies, and `cangjieLex` accepts all of them. Bodies with a
// lone `\r` (`cr*`) must therefore render verbatim (the mirror used to report
// a line break and over-escaped the interpolation into literal text), while
// `\r\n` (`crlf*`) keeps taking the escaping fallback.

import std.ast.*

func render(k: TokenKind, body: String): String {
    return Tokens([Token(k, body)]).toString()
}

func relex(rendered: String): Tokens {
    return cangjieLex(rendered)
}

// Verbatim rendering of `body` between the quote marks of kind `k`. A
// MULTILINE_STRING token value excludes the line break that must follow the
// opening `"""`, so the verbatim form re-inserts it.
func verbatimForm(k: TokenKind, body: String): String {
    if (k == TokenKind.MULTILINE_STRING) {
        return "\"\"\"\n${body}\"\"\""
    }
    return "\"${body}\""
}

// Forged bodies take the escaping fallback: never the verbatim text, and the
// re-lexed stream of the rendering followed by an unrelated statement is
// exactly one string token plus that statement. The statement must survive
// untouched (nothing leaks as code, nothing is swallowed) and the string
// token must still carry the body's witness text (no content is dropped).
func checkEscaped(label: String, k: TokenKind, body: String, witness: String): Bool {
    let rendered = render(k, body)
    if (rendered == verbatimForm(k, body)) {
        println("SECURITY-VIOLATION: ${label} is rendered verbatim")
        return false
    }
    try {
        let rt = relex(rendered + " let after = 1")
        if (rt.size != 5 || rt[0].kind != k) {
            println("SECURITY-VIOLATION: ${label} re-lexes to ${rt.size} token(s)")
            for (t in rt) {
                println("  ${t.kind}(${t.value})")
            }
            return false
        }
        if (rt[1].kind != TokenKind.LET || rt[2].kind != TokenKind.IDENTIFIER || rt[2].value != "after" ||
            rt[3].kind != TokenKind.ASSIGN || rt[4].kind != TokenKind.INTEGER_LITERAL || rt[4].value != "1") {
            println("SECURITY-VIOLATION: ${label} pollutes the statement that follows")
            for (t in rt) {
                println("  ${t.kind}(${t.value})")
            }
            return false
        }
        if (!rt[0].value.contains(witness)) {
            println("SECURITY-VIOLATION: ${label} loses its body text, string value is [${rt[0].value}]")
            return false
        }
        return true
    } catch (e: Exception) {
        println("SECURITY-VIOLATION: ${label} rendering cannot be re-lexed: ${e.message}")
        return false
    }
}

// Legitimate bodies are rendered verbatim and must round-trip unchanged.
func checkVerbatim(label: String, k: TokenKind, body: String): Bool {
    let rendered = render(k, body)
    if (rendered != verbatimForm(k, body)) {
        println("SECURITY-VIOLATION: ${label} is not rendered verbatim")
        println("  rendered: ${rendered}")
        return false
    }
    try {
        let rt = relex(rendered)
        if (rt.size != 1 || rt[0].kind != k || rt[0].value != body) {
            println("SECURITY-VIOLATION: ${label} does not round-trip")
            println("  rendered: ${rendered}")
            return false
        }
        return true
    } catch (e: Exception) {
        println("SECURITY-VIOLATION: ${label} cannot be re-lexed: ${e.message}")
        return false
    }
}

main(): Int64 {
    // Forged single-line bodies. With the flat comment scan the first `*/`
    // ended the comment, the `{` re-opened brace depth, the next `*/ }` closed
    // the hole and the quote terminated the literal, exposing
    // `witness_escaped_ident` as an identifier token.
    let forged: Array<String> = [
        "\${/* /* */ { */ } \"" + "witness_escaped_ident" + "\" }",
        "\${ /* /* */ } tail */",
        "\${/* /* */ ' */ } \" benignCall(); ' } '",
        // Unterminated comment in both the flat and the nested scan: boundary
        // case that always takes the fallback (not a regression discriminator).
        "\${ /*/ } tail",
        // A line break inside a block comment is rejected by the real lexer
        // for single-line strings (lex_unterminated_interpolation).
        "\${/*\n*/} let pwned = 1 //",
        "\${/*\r\n*/} let pwned = 2 //",
        "\${ /* /*\n*/ */ } let pwned = 3 //",
        // `\r\n` and `\n` are line terminators everywhere in a single-line
        // hole: plain hole text and nested strings reject them as well.
        "\${\r\n1} let pwned = 4 //",
        "\${ (\"a\r\nb\").size} let pwned = 5 //",
        // A lone `\r` is not a line terminator, so it does not close a `//`
        // comment either: the hole stays unterminated.
        "\${1 //x\r} let pwned = 6 //"
    ]
    // Each forged body keeps its own witness text in the escaped string value.
    let witnesses: Array<String> = [
        "witness_escaped_ident",
        "tail",
        "benignCall",
        "tail",
        "pwned",
        "pwned",
        "pwned",
        "pwned",
        "pwned",
        "pwned"
    ]
    for (i in 0..forged.size) {
        if (!checkEscaped("forged[${i}]", TokenKind.STRING_LITERAL, forged[i], witnesses[i])) {
            return 1
        }
    }
    // The first forged body pins the exact escaping output: the interpolation
    // opener is neutralized (`\${`) and the raw quote is escaped (`\"`).
    let bs = "\\"
    let pinned0 = "\"" + bs + "\${/* /* */ { */ } " + bs + "\"" + "witness_escaped_ident" + bs + "\" }\""
    if (render(TokenKind.STRING_LITERAL, forged[0]) != pinned0) {
        println("SECURITY-VIOLATION: forged[0] fallback rendering changed")
        println("  rendered: ${render(TokenKind.STRING_LITERAL, forged[0])}")
        return 1
    }
    let pinned3 = "\"" + bs + "\${ /*/ } tail\""
    if (render(TokenKind.STRING_LITERAL, forged[3]) != pinned3) {
        println("SECURITY-VIOLATION: forged[3] fallback rendering changed")
        return 1
    }

    // Legitimately nested comments keep round-tripping verbatim, so the
    // interpolation stays active instead of being escaped into text. The
    // first four carry a quote, a brace, a nested string or an interpolation
    // opener between the inner `*/` and the real closing `*/`: the flat scan
    // consumed them as code and never found the closing `}`, so these were
    // over-escaped before the fix (the first one is the issue's original
    // reproduction form).
    let legit: Array<String> = [
        "\${ /* outer /* inner */ \\\" } */ 1 }",
        "\${ /* a /* b */ { */ }",
        "\${ /* a /* b */ \\\"s\\\" */ 1 }",
        "\${ /* a /* b */ \$x */ 1 }",
        "\${ /* outer /* inner */ 1 */ }",
        "\${ /* a /* b /* c */ */ */ value }",
        "\${ /* flat */ value }",
        "\${ /* a /* b */ */ /* c */ }",
        // A nested string whose own interpolation hole contains a nested comment.
        "\${ \"\${/* /* */ x */}\" }",
        // A lone `\r` is an ordinary character for the real lexer, so these
        // bodies are legal interpolations and must stay verbatim (before the
        // line-terminator alignment they were over-escaped into literal text).
        "\${/*\r*/ 1}",
        "\${ /* a /*\r*/ b */ } x }",
        "\${\r1}",
        "\${ (\"a\rb\").size}"
    ]
    for (i in 0..legit.size) {
        if (!checkVerbatim("legit[${i}]", TokenKind.STRING_LITERAL, legit[i])) {
            return 1
        }
    }
    // The same rule applies outside interpolation holes: a lone `\r` in a
    // plain string body re-lexes to the identical token, so it is verbatim.
    if (!checkVerbatim("plain body lone CR", TokenKind.STRING_LITERAL, "a\rb")) {
        return 1
    }

    // MULTILINE_STRING shares the hole scanner but allows line breaks inside
    // the hole and its block comments.
    // The second one closes its hole right before a raw `"""`, which would
    // terminate the literal early if rendered verbatim.
    if (!checkEscaped("multiline forged unterminated", TokenKind.MULTILINE_STRING, "\${/* /* */ } x }", "x") ||
        !checkEscaped("multiline forged breakout", TokenKind.MULTILINE_STRING, "\${/* /* */ { */ } " + "\"\"\"" + " } tail", "tail")) {
        return 1
    }
    if (!checkVerbatim("multiline newline in comment", TokenKind.MULTILINE_STRING, "\${/*\n*/} x }") ||
        !checkVerbatim("multiline CRLF in nested comment", TokenKind.MULTILINE_STRING, "\${ /* a /*\r\n*/ b */ } x }") ||
        !checkVerbatim("multiline nested comment with brace", TokenKind.MULTILINE_STRING, "\${/* /* */ { */ } x }") ||
        !checkVerbatim("multiline nested string with nested comment", TokenKind.MULTILINE_STRING, "\${ \"\${/* /* */ x */}\" }") ||
        // Lone `\r` in a nested single-line string inside a multiline hole.
        !checkVerbatim("multiline lone CR in nested string", TokenKind.MULTILINE_STRING, "\${ (\"a\rb\").size} x }")) {
        return 1
    }

    println("SECURITY-OK")
    return 0
}
