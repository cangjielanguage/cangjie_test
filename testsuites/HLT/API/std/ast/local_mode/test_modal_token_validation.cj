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

func typeModal(t: TypeNode): ModalInfo {
    match (t) {
        case p: PrimitiveType => p.modal
        case r: RefType => r.modal
        case q: QualifiedType => q.modal
        case pt: ParenType => pt.modal
        case tt: TupleType => tt.modal
        case st: ThisType => st.modal
        case ft: PrefixType => ft.modal
        case fnt: FuncType => fnt.modal
        case vt: VArrayType => vt.modal
        case _ => throw Exception("unreachable TypeNode subtype")
    }
}

@Test
class Test_test_modal_token_validation {
    // the at prop accepts a positioned AT token and rejects every other kind,
    // keeping the previous token on rejection
    @TestCase
    func atTokenValidation(): Unit {
        let modal = typeModal(parseType(cangjieLex("Value @local!")))
        let at = Token(TokenKind.AT).addPosition(1, 2, 3)
        modal.at = at
        @Expect(modal.at == at, true)
        var e = @ExpectThrows[ASTException](modal.at = Token(TokenKind.IDENTIFIER, "at"))
        @Expect(e?.message, Some("Illegal token kind: expected '${TokenKind.AT}', got '${TokenKind.IDENTIFIER}'."))
        @Expect(modal.at == at, true)
        var e2 = @ExpectThrows[ASTException](modal.at = Token())
        @Expect(e2?.message, Some("Illegal token kind: expected '${TokenKind.AT}', got '${TokenKind.ILLEGAL}'."))
        @Expect(modal.at == at, true)
    }

    // the local prop accepts the local identifier and rejects wrong spellings
    // and wrong kinds, keeping the previous token on rejection
    @TestCase
    func localTokenValidation(): Unit {
        let modal = typeModal(parseType(cangjieLex("Value @local!")))
        let local = Token(TokenKind.IDENTIFIER, "local").addPosition(1, 2, 4)
        modal.local = local
        @Expect(modal.local == local, true)
        var e = @ExpectThrows[ASTException](modal.local = Token(TokenKind.IDENTIFIER, "other"))
        @Expect(e?.message, Some("Illegal token value: expected 'local', got 'other'."))
        @Expect(modal.local == local, true)
        var e2 = @ExpectThrows[ASTException](modal.local = Token(TokenKind.INT64))
        @Expect(e2?.message, Some("Illegal token kind: expected '${TokenKind.IDENTIFIER}', got '${TokenKind.INT64}'."))
        @Expect(modal.local == local, true)
        var e3 = @ExpectThrows[ASTException](modal.local = Token())
        @Expect(e3?.message, Some("Illegal token kind: expected '${TokenKind.IDENTIFIER}', got '${TokenKind.ILLEGAL}'."))
        @Expect(modal.local == local, true)
    }

    // all three modal markers are assignable and reject wrong kinds, keeping
    // the previous marker on rejection
    @TestCase
    func markerTokenValidation(): Unit {
        let modal = typeModal(parseType(cangjieLex("Value @local!")))
        for (marker in [Token(TokenKind.BITNOT), Token(TokenKind.NOT), Token(TokenKind.QUEST)]) {
            modal.marker = marker
            @Expect(modal.marker == marker, true)
            var e = @ExpectThrows[ASTException](modal.marker = Token(TokenKind.ADD))
            @Expect(e?.message, Some("Illegal token kind: expected ${TokenKind.BITNOT}, ${TokenKind.NOT} or ${TokenKind.QUEST}, got '${TokenKind.ADD}'."))
            @Expect(modal.marker == marker, true)
            var e2 = @ExpectThrows[ASTException](modal.marker = Token(TokenKind.IDENTIFIER, "!"))
            @Expect(e2?.message, Some("Illegal token kind: expected ${TokenKind.BITNOT}, ${TokenKind.NOT} or ${TokenKind.QUEST}, got '${TokenKind.IDENTIFIER}'."))
            @Expect(modal.marker == marker, true)
            var e3 = @ExpectThrows[ASTException](modal.marker = Token())
            @Expect(e3?.message, Some("Illegal token kind: expected ${TokenKind.BITNOT}, ${TokenKind.NOT} or ${TokenKind.QUEST}, got '${TokenKind.ILLEGAL}'."))
            @Expect(modal.marker == marker, true)
        }
    }

    // the this prop accepts a positioned THIS token and rejects every other
    // kind, keeping the previous token on rejection
    @TestCase
    func thisTokenValidation(): Unit {
        let receiver = ThisParam()
        let thisToken = Token(TokenKind.THIS).addPosition(1, 3, 1)
        receiver.`this` = thisToken
        @Expect(receiver.`this` == thisToken, true)
        var e = @ExpectThrows[ASTException](receiver.`this` = Token(TokenKind.IDENTIFIER, "this"))
        @Expect(e?.message, Some("Illegal token kind: expected '${TokenKind.THIS}', got '${TokenKind.IDENTIFIER}'."))
        @Expect(receiver.`this` == thisToken, true)
        var e2 = @ExpectThrows[ASTException](receiver.`this` = Token(TokenKind.COMMA))
        @Expect(e2?.message, Some("Illegal token kind: expected '${TokenKind.THIS}', got '${TokenKind.COMMA}'."))
        @Expect(receiver.`this` == thisToken, true)
        var e3 = @ExpectThrows[ASTException](receiver.`this` = Token())
        @Expect(e3?.message, Some("Illegal token kind: expected '${TokenKind.THIS}', got '${TokenKind.ILLEGAL}'."))
        @Expect(receiver.`this` == thisToken, true)
    }
}
