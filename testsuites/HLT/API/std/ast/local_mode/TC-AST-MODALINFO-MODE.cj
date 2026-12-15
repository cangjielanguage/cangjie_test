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
class Test_TC_AST_MODALINFO_MODE {
    // AST-009/014: a node's default ModalInfo is MODAL_NONE and Empty() is true
    @TestCase
    func ast009_defaultModalIsEmpty(): Unit {
        let plain = typeModal(parseType(cangjieLex("Value")))
        @Expect(plain.mode == ASTMode.MODAL_NONE, true)
        @Expect(plain.isEmpty(), true)
    }

    // parse consistency: source spelling maps to exactly one mode (spec anchor)
    @TestCase
    func ast014_sourceSpellingsReadModes(): Unit {
        @Expect(typeModal(parseType(cangjieLex("Value @local!"))).mode == ASTMode.MODAL_FULL, true)
        @Expect(typeModal(parseType(cangjieLex("Value @local?"))).mode == ASTMode.MODAL_HALF, true)
        @Expect(typeModal(parseType(cangjieLex("Value @~local"))).mode == ASTMode.MODAL_NOT, true)
        @Expect(!typeModal(parseType(cangjieLex("Value @local?"))).isEmpty(), true)
    }

    // AST-012 note: writing marker alone must not change mode; AST-013 note:
    // writing mode must not rebuild the token props
    @TestCase
    func ast012_writesPreserveCounterpart(): Unit {
        let m = typeModal(parseType(cangjieLex("Value @local!")))
        m.marker = Token(TokenKind.BITNOT)
        @Expect(m.mode == ASTMode.MODAL_FULL, true)
        let oldMarker = m.marker
        m.mode = ASTMode.MODAL_HALF
        @Expect(m.mode == ASTMode.MODAL_HALF, true)
        @Expect(m.marker == oldMarker, true)
    }

    // AST-013 example: node-level write through the modal prop
    @TestCase
    func ast013_nodeModalWriteRead(): Unit {
        let node = PrimitiveType()
        let info = node.modal
        info.mode = ASTMode.MODAL_FULL
        @Expect(node.modal.mode == ASTMode.MODAL_FULL, true)
    }
}
