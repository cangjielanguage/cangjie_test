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

// parse and token-roundtrip must agree on both the mode and the Empty state;
// returns true when they do
func modeRoundtripMatches(source: String, expected: ASTMode, absent: Bool): Bool {
    let parsed = parseType(cangjieLex(source))
    let parsedModal = typeModal(parsed)
    if (parsedModal.mode != expected || parsedModal.isEmpty() != absent) { return false }
    let roundtrip = parseType(parsed.toTokens())
    let roundtripModal = typeModal(roundtrip)
    if (roundtripModal.mode != expected || roundtripModal.isEmpty() != absent) { return false }
    return true
}

@Test
class Test_modal_info_is_empty {
    // the plain spelling carries MODAL_NONE with Empty true, and all three
    // explicit @local spellings carry their mode with Empty false through a
    // token roundtrip
    @TestCase
    func noneModeParseRoundtrip(): Unit {
        @Expect(modeRoundtripMatches("Value", ASTMode.MODAL_NONE, true), true)
    }

    @TestCase
    func notModeParseRoundtrip(): Unit {
        @Expect(modeRoundtripMatches("Value @~local", ASTMode.MODAL_NOT, false), true)
    }

    @TestCase
    func halfModeParseRoundtrip(): Unit {
        @Expect(modeRoundtripMatches("Value @local?", ASTMode.MODAL_HALF, false), true)
    }

    @TestCase
    func fullModeParseRoundtrip(): Unit {
        @Expect(modeRoundtripMatches("Value @local!", ASTMode.MODAL_FULL, false), true)
    }
}
