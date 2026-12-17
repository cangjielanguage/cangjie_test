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
class Test_exclave_constructor_errors {
    // init(Tokens) rejects every malformed input with the constructor
    // diagnostic, and accepts a well-formed exclave expression
    @TestCase
    func constructorRejectsMalformedInput(): Unit {
        for (input in ["exclave {", "exclave", "exclave { let value = }", "1", ""]) {
            let e = @ExpectThrows[ASTException](ExclaveExpr(cangjieLex(input)))
            @Expect(e?.message, "Cannot construct the 'ExclaveExpr' node.")
        }
        let valid = ExclaveExpr(cangjieLex("exclave { 1 }"))
        @Expect(valid.keyword.kind == TokenKind.EXCLAVE, true)
    }
}
