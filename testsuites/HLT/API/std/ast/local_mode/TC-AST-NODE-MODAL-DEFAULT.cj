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
class Test_TC_AST_NODE_MODAL_DEFAULT {
    // AST-016/017/018/019: default nodes carry an empty MODAL_NONE modal
    @TestCase
    func ast016_defaultModalEmpty(): Unit {
        @Expect(PrimitiveType().modal.isEmpty(), true)
        @Expect(PrimitiveType().modal.mode == ASTMode.MODAL_NONE, true)
        @Expect(CallExpr().modal.isEmpty(), true)
        @Expect(PrimitiveTypeExpr().modal.isEmpty(), true)
        @Expect(FuncDecl().modal.isEmpty(), true)
    }

    // AST-020: thisParam defaults to None, accepts Some round-trip
    @TestCase
    func ast020_thisParamDefaultRoundtrip(): Unit {
        let f = FuncDecl()
        @Expect(f.thisParam.isNone(), true)
        let receiver = ThisParam()
        f.thisParam = Some(receiver)
        @Expect(f.thisParam.isSome(), true)
    }

    // AST-016: modal prop replace with a ModalInfo taken from a parsed node
    @TestCase
    func ast016_modalPropReplaceReadback(): Unit {
        let src = typeModal(parseType(cangjieLex("Value @local!")))
        let dst = PrimitiveType()
        dst.modal = src
        @Expect(dst.modal.mode == ASTMode.MODAL_FULL, true)
        @Expect(dst.modal.local.value, "local")
    }
}
