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

class RecvCounter <: Visitor {
    public var receivers: Int64 = 0
    public override func visit(_: ThisParam): Unit { receivers++ }
}

@Test
class Test_TC_AST_THISPARAM {
    // AST-021/023/027: init() defaults -- THIS token, empty modal, empty comma
    // token; default toTokens is a single this token
    @TestCase
    func ast021_thisParamDefaults(): Unit {
        let p = ThisParam()
        @Expect(p.`this`.kind == TokenKind.THIS, true)
        @Expect(p.modal.isEmpty(), true)
        @Expect(p.comma.value, "")
        let t0 = p.toTokens()
        @Expect(t0.size, 1)
        @Expect(t0[0].kind == TokenKind.THIS, true)
        @Expect(t0[0].value, "this")
    }

    // AST-024: this token readback after a positioned write
    @TestCase
    func ast024_thisTokenWriteRead(): Unit {
        let p = ThisParam()
        p.`this` = Token(TokenKind.THIS).addPosition(2, 1, 1)
        @Expect(p.`this`.kind == TokenKind.THIS, true)
    }

    // AST-022 divergence: init(Tokens) rejects every receiver spelling on this
    // SDK (bare this / trailing comma / typed / modal forms all raise
    // ASTException); the official LLT base file never constructs ThisParam
    // from tokens either.
    //
    // AST-026: comma accepts a COMMA token, rejects non-COMMA kinds (an empty
    // Token() is ILLEGAL kind and is rejected on this SDK too); toTokens
    // carries this followed by the comma
    @TestCase
    func ast026_commaValidation(): Unit {
        let p = ThisParam()
        p.comma = Token(TokenKind.COMMA)
        @Expect(p.comma.kind == TokenKind.COMMA, true)
        var e = @ExpectThrows[ASTException](p.comma = Token(TokenKind.IDENTIFIER, "x"))
        @Expect(e?.message, Some("Illegal token kind: expected '${TokenKind.COMMA}', got '${TokenKind.IDENTIFIER}'."))
        var e2 = @ExpectThrows[ASTException](p.comma = Token())
        @Expect(e2?.message, Some("Illegal token kind: expected '${TokenKind.COMMA}', got '${TokenKind.ILLEGAL}'."))
        p.comma = Token(TokenKind.COMMA)
        let t = p.toTokens()
        @Expect(t.size, 2)
        @Expect(t[0].kind == TokenKind.THIS, true)
        @Expect(t[1].kind == TokenKind.COMMA, true)
    }

    // AST-025: modal write-read with a consistent ModalInfo from a parsed node
    @TestCase
    func ast025_modalWriteRead(): Unit {
        let p = ThisParam()
        p.modal = typeModal(parseType(cangjieLex("Value @local?")))
        @Expect(p.modal.mode == ASTMode.MODAL_HALF, true)
    }

    // AST-027: toTokens is this followed by the modal tokens (3 for @local?)
    @TestCase
    func ast027_toTokensWithModal(): Unit {
        let p = ThisParam()
        p.modal = typeModal(parseType(cangjieLex("Value @local?")))
        let t1 = p.toTokens()
        @Expect(t1.size, 4)
        @Expect(t1[1].value, "@")
        @Expect(t1[2].value, "local")
        @Expect(t1[3].value, "?")
    }

    // AST-028: traverse visits the receiver node
    @TestCase
    func ast028_traverseVisits(): Unit {
        let p = ThisParam()
        let v = RecvCounter()
        p.traverse(v)
        @Expect(v.receivers >= 1, true)
    }
}
