/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// EXEC: %compiler %cmp_opt_chir2hlir  %coverage_opt %f -o %output
// RUN-EXEC: %run %run_opt %output %run_args

internal import std.ast.{Token, TokenKind, Tokens, parseProgram}

func mk(kind: TokenKind, value: String): Token {
    // All tokens share the same non-default position, to exercise the nodes.cj guard.
    return Token(kind, value).addPosition(0, 1, 1)
}

func mkDefault(kind: TokenKind, value: String): Token {
    // Default position (0,0,0), matching the issue reproduction.
    return Token(kind, value)
}

func makeImport(modifier: TokenKind, modifierText: String): Tokens {
    return Tokens([
        mk(modifier, modifierText),
        mk(TokenKind.IMPORT, "import"),
        mk(TokenKind.IDENTIFIER, "base"),
        mk(TokenKind.DOT, "."),
        mk(TokenKind.MUL, "*"),
        mk(TokenKind.NL, "\n")
    ])
}

func makeDefaultImport(modifier: TokenKind, modifierText: String): Tokens {
    return Tokens([
        mkDefault(modifier, modifierText),
        mkDefault(TokenKind.IMPORT, "import"),
        mkDefault(TokenKind.IDENTIFIER, "base"),
        mkDefault(TokenKind.DOT, "."),
        mkDefault(TokenKind.MUL, "*"),
        mkDefault(TokenKind.NL, "\n")
    ])
}

func makeRealPrivateImport(samePos: Bool): Tokens {
    // Real lexer positions: private@1:1 import@1:8 base@1:15 .@1:19 *@1:20 NL@1:21.
    // samePos forces all tokens to 1:1 to cover the equal-position fallback boundary.
    if (samePos) {
        return makeImport(TokenKind.PRIVATE, "private")
    }
    return Tokens([
        Token(TokenKind.PRIVATE, "private").addPosition(0, 1, 1),
        Token(TokenKind.IMPORT, "import").addPosition(0, 1, 8),
        Token(TokenKind.IDENTIFIER, "base").addPosition(0, 1, 15),
        Token(TokenKind.DOT, ".").addPosition(0, 1, 19),
        Token(TokenKind.MUL, "*").addPosition(0, 1, 20),
        Token(TokenKind.NL, "\n").addPosition(0, 1, 21)
    ])
}

func checkModifier(modifier: TokenKind, modifierText: String, expected: String): Int64 {
    let input = makeImport(modifier, modifierText)
    let program = parseProgram(input)
    if (program.importLists.size != 1) {
        return 1
    }
    if (program.importLists[0].modifier.kind != modifier) {
        return 2
    }
    if (program.toTokens().toString() != "${expected} import base.*\n") {
        return 3
    }
    return 0
}

func checkDefaultPositionModifier(modifier: TokenKind, modifierText: String, expected: String): Int64 {
    let input = makeDefaultImport(modifier, modifierText)
    let program = parseProgram(input)
    if (program.importLists.size != 1) {
        return 1
    }
    if (program.importLists[0].modifier.kind != modifier) {
        return 2
    }
    if (program.toTokens().toString() != "${expected} import base.*\n") {
        return 3
    }
    return 0
}

main(): Int64 {
    // Same-position tokens with a non-default position (nodes.cj isValidToken path).
    var ret = checkModifier(TokenKind.PUBLIC, "public", "public")
    if (ret != 0) {
        return 10 + ret
    }
    ret = checkModifier(TokenKind.PROTECTED, "protected", "protected")
    if (ret != 0) {
        return 20 + ret
    }
    ret = checkModifier(TokenKind.INTERNAL, "internal", "internal")
    if (ret != 0) {
        return 30 + ret
    }
    // Default-position tokens (0,0,0): catches the old nodes.cj import_.pos != beginPos guard.
    ret = checkDefaultPositionModifier(TokenKind.PUBLIC, "public", "public")
    if (ret != 0) {
        return 40 + ret
    }
    ret = checkDefaultPositionModifier(TokenKind.PROTECTED, "protected", "protected")
    if (ret != 0) {
        return 50 + ret
    }
    ret = checkDefaultPositionModifier(TokenKind.INTERNAL, "internal", "internal")
    if (ret != 0) {
        return 60 + ret
    }
    // Explicit private import with real distinct lexer positions must keep the modifier.
    let privateProgram = parseProgram(makeRealPrivateImport(false))
    if (privateProgram.importLists.size != 1) {
        return 70
    }
    if (privateProgram.importLists[0].modifier.kind != TokenKind.PRIVATE) {
        return 71
    }
    if (privateProgram.toTokens().toString() != "private import base.*\n") {
        return 72
    }
    // Equal-position explicit private is indistinguishable from no modifier in the
    // ReExportKind_PRIVATE schema encoding, so it keeps the old no-modifier behavior.
    let samePosPrivate = parseProgram(makeRealPrivateImport(true))
    if (samePosPrivate.importLists.size != 1) {
        return 80
    }
    if (samePosPrivate.importLists[0].modifier.kind != TokenKind.ILLEGAL) {
        return 81
    }
    if (samePosPrivate.toTokens().toString() != "import base.*\n") {
        return 82
    }
    let plain = parseProgram(Tokens([
        mk(TokenKind.IMPORT, "import"),
        mk(TokenKind.IDENTIFIER, "base"),
        mk(TokenKind.DOT, "."),
        mk(TokenKind.MUL, "*"),
        mk(TokenKind.NL, "\n")
    ]))
    if (plain.importLists.size != 1) {
        return 4
    }
    if (plain.importLists[0].modifier.kind != TokenKind.ILLEGAL) {
        return 5
    }
    if (plain.toTokens().toString() != "import base.*\n") {
        return 6
    }
    return 0
}
