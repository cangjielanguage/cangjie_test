/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC: %compiler %cmp_opt --experimental --enable-local-mode -o %output %f --mock=off %cmp_utest_opt
// RUN-EXEC: %run %run_opt %output %run_utest_opt %run_args

import std.ast.*
import std.unittest.*
import std.unittest.common.*
import std.unittest.testmacro.*

class ExCounter <: Visitor {
    public var exclaves: Int64 = 0
    public override func visit(_: ExclaveExpr): Unit { exclaves++ }
}

@Test
class Test_TC_AST_EXCLAVE {
    // AST-036/037: new TokenKind items exist and the lexer maps the exclave
    // and demode spellings onto them
    @TestCase
    func ast036_tokenLexicalText(): Unit {
        @Expect(Token(TokenKind.EXCLAVE).value, "exclave")
        @Expect(Token(TokenKind.DEMODE).value, "demode")
        @Expect(cangjieLex("exclave { 0 }")[0].kind == TokenKind.EXCLAVE, true)
        @Expect(cangjieLex("demode x")[0].kind == TokenKind.DEMODE, true)
    }

    // AST-029/031: init() defaults -- EXCLAVE keyword; toTokens carries the
    // keyword only (the default block adds no tokens)
    @TestCase
    func ast029_defaultInit(): Unit {
        let e = ExclaveExpr()
        @Expect(e.keyword.kind == TokenKind.EXCLAVE, true)
        @Expect(e.keyword.value, "exclave")
        let t = e.toTokens()
        @Expect(t.size >= 1, true)
        @Expect(t[0].kind == TokenKind.EXCLAVE, true)
        @Expect(t[0].value, "exclave")
    }

    // AST-030: init(Tokens) succeeds on a full exclave expression
    @TestCase
    func ast030_initFromTokensAccepts(): Unit {
        let e2 = ExclaveExpr(cangjieLex("exclave { 0 }"))
        @Expect(e2.keyword.kind == TokenKind.EXCLAVE, true)
        @Expect(e2.toTokens()[0].value, "exclave")
    }

    // AST-030: init(Tokens) failure paths raise ASTException with the
    // constructor diagnostic
    @TestCase
    func ast030_initFromTokensRejects(): Unit {
        var e = @ExpectThrows[ASTException](ExclaveExpr(Tokens()))
        @Expect(e?.message, Some("Cannot construct the 'ExclaveExpr' node."))
        var e2 = @ExpectThrows[ASTException](ExclaveExpr(cangjieLex("0")))
        @Expect(e2?.message, Some("Cannot construct the 'ExclaveExpr' node."))
    }

    // AST-032: keyword setter accepts EXCLAVE and rejects any other kind
    @TestCase
    func ast032_keywordSetterValidation(): Unit {
        let e = ExclaveExpr()
        e.keyword = Token(TokenKind.EXCLAVE)
        @Expect(e.keyword.value, "exclave")
        var kw = @ExpectThrows[ASTException](e.keyword = Token(TokenKind.IDENTIFIER, "exclave"))
        @Expect(kw?.message, Some("Illegal token kind: expected '${TokenKind.EXCLAVE}', got '${TokenKind.IDENTIFIER}'."))
    }

    // AST-033: block replace with a block taken from another parsed exclave
    // expression (the prop is spelled `block` on this SDK; Block has no
    // public init(Tokens) either), read back through toTokens
    @TestCase
    func ast033_blockReplaceReadback(): Unit {
        let e = ExclaveExpr()
        e.block = ExclaveExpr(cangjieLex("exclave { 42 }")).block
        @Expect(e.block.toTokens()[0].value, "{")
    }

    // AST-035: traverse visits the expression
    @TestCase
    func ast035_traverseVisits(): Unit {
        let e3 = ExclaveExpr(cangjieLex("exclave { 0 }"))
        let v = ExCounter()
        e3.traverse(v)
        @Expect(v.exclaves, 1)
    }
}
