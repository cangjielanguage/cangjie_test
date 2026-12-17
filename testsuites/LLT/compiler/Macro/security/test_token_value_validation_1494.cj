// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: %n.expect.out
// EXEC: %compiler %cmp_opt %f -o %output
// EXEC: %run %run_opt %output > %n.%realOut 2>&1
// EXEC: %diff %n.expect.out %n.%realOut

// Guard for issue 1494: a std.ast Token value carrying unescaped double
// quotes must not be re-renderable as source code that re-lexes to more
// tokens than intended (code injection). Validation happens at render time:
// token construction stays permissive (macro pipelines legitimately build
// tokens whose values are consumed directly), and toString escapes the
// literal body, so the rendered source re-lexes back to a single token
// instead of injecting new declarations.

import std.ast.*

func checkSingleString(label: String, tok: Token): Bool {
    let rendered = Tokens([tok]).toString()
    let rt = cangjieLex(rendered)
    if (rt.size != 1 || rt[0].kind != TokenKind.STRING_LITERAL) {
        println("SECURITY-VIOLATION: ${label} re-lexes to unexpected tokens")
        println(rendered)
        return false
    }
    true
}

main(): Int64 {
    let tok = Token(TokenKind.STRING_LITERAL, "x\"; let pwned = 1; let y = \"")
    let rendered = Tokens([tok]).toString()
    let rt = cangjieLex(rendered)
    if (rt.size != 1 || rt[0].kind != TokenKind.STRING_LITERAL) {
        println("SECURITY-VIOLATION: rendered source re-lexes to injected code")
        println(rendered)
        return 1
    }
    // benign control: ordinary values keep round-tripping as one token
    let lit = (parseExpr(Tokens([Token(TokenKind.STRING_LITERAL, "hello")])) as LitConstExpr).getOrThrow()
    let rt2 = cangjieLex(lit.toTokens().toString())
    if (rt2.size != 1 || rt2[0].kind != TokenKind.STRING_LITERAL || rt2[0].value != "hello") {
        println("SECURITY-VIOLATION: benign control broke")
        return 1
    }
    // boundary controls: escaped quote, trailing backslash, LF/CR and empty
    // values must all stay inside one string token after render-time escaping
    if (!checkSingleString("escaped quote", Token(TokenKind.STRING_LITERAL, "a\"b")) ||
        !checkSingleString("trailing backslash", Token(TokenKind.STRING_LITERAL, "tail\\")) ||
        !checkSingleString("bare line breaks", Token(TokenKind.STRING_LITERAL, "line1\nline2\rline3")) ||
        !checkSingleString("empty string", Token(TokenKind.STRING_LITERAL, ""))) {
        return 1
    }
    println("SECURITY-OK")
    return 0
}
