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

@Test
class Test_TC_AST_MODE_ENUM {
    // AST-001~007: four enum items exist and eq/ne agree over the full 4x4
    // matrix (eq matches item identity, ne is the inverse)
    @TestCase
    func ast001_enumEqNeMatrix(): Unit {
        let modes = [ASTMode.MODAL_NONE, ASTMode.MODAL_NOT, ASTMode.MODAL_HALF, ASTMode.MODAL_FULL]
        for (a in modes) {
            for (b in modes) {
                @Expect((a == b) == (a.toString() == b.toString()), true)
                @Expect((a != b) == !(a == b), true)
            }
        }
        @Expect(ASTMode.MODAL_FULL == ASTMode.MODAL_FULL, true)
        @Expect(ASTMode.MODAL_FULL != ASTMode.MODAL_HALF, true)
        @Expect(ASTMode.MODAL_NONE != ASTMode.MODAL_NOT && ASTMode.MODAL_NONE != ASTMode.MODAL_HALF
            && ASTMode.MODAL_NOT != ASTMode.MODAL_FULL && ASTMode.MODAL_HALF != ASTMode.MODAL_FULL, true)
    }

    // AST-008: toString returns the enum item name, not the @local source spelling
    @TestCase
    func ast008_toStringItemNames(): Unit {
        @Expect(ASTMode.MODAL_NONE.toString(), "MODAL_NONE")
        @Expect(ASTMode.MODAL_NOT.toString(), "MODAL_NOT")
        @Expect(ASTMode.MODAL_HALF.toString(), "MODAL_HALF")
        @Expect(ASTMode.MODAL_FULL.toString(), "MODAL_FULL")
        @Expect(ASTMode.MODAL_FULL.toString() != "@local!", true)
    }
}
