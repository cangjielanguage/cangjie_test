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
class Test_TC_AST_MODALINFO_TOTOKENS {
    // AST-015: no-mode toTokens is an empty sequence
    @TestCase
    func ast015_noModeToTokensEmpty(): Unit {
        let none = typeModal(parseType(cangjieLex("Value")))
        @Expect(none.toTokens().size, 0)
    }

    // AST-015: NOT spelling emits @ ~ local
    @TestCase
    func ast015_notSpellingToTokens(): Unit {
        let notInfo = typeModal(parseType(cangjieLex("Value @~local")))
        let tNot = notInfo.toTokens()
        @Expect(tNot.size, 3)
        @Expect(tNot[0].kind == TokenKind.AT, true)
        @Expect(tNot[0].value, "@")
        @Expect(tNot[1].kind == TokenKind.BITNOT, true)
        @Expect(tNot[1].value, "~")
        @Expect(tNot[2].kind == TokenKind.IDENTIFIER, true)
        @Expect(tNot[2].value, "local")
    }

    // AST-015: HALF spelling emits @ local ?
    @TestCase
    func ast015_halfSpellingToTokens(): Unit {
        let halfInfo = typeModal(parseType(cangjieLex("Value @local?")))
        let tHalf = halfInfo.toTokens()
        @Expect(tHalf.size, 3)
        @Expect(tHalf[0].value, "@")
        @Expect(tHalf[1].value, "local")
        @Expect(tHalf[2].value, "?")
        @Expect(tHalf[2].kind == TokenKind.QUEST, true)
    }

    // AST-015: FULL spelling emits @ local !
    @TestCase
    func ast015_fullSpellingToTokens(): Unit {
        let fullInfo = typeModal(parseType(cangjieLex("Value @local!")))
        let tFull = fullInfo.toTokens()
        @Expect(tFull.size, 3)
        @Expect(tFull[0].value, "@")
        @Expect(tFull[1].value, "local")
        @Expect(tFull[2].value, "!")
        @Expect(tFull[2].kind == TokenKind.NOT, true)
    }

    // AST-010/011/012: read side of at / local / marker
    @TestCase
    func ast010_modalTokenPropsRead(): Unit {
        let fullInfo = typeModal(parseType(cangjieLex("Value @local!")))
        @Expect(fullInfo.at.kind == TokenKind.AT, true)
        @Expect(fullInfo.local.value, "local")
        @Expect(fullInfo.marker.kind == TokenKind.NOT, true)
    }
}
