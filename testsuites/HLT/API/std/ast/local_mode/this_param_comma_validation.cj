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
class Test_this_param_comma_validation {
    // the comma prop accepts a positioned COMMA token and rejects every other
    // kind with the common token diagnostic, keeping the previous comma on
    // rejection
    @TestCase
    func commaValidation(): Unit {
        let node = ThisParam()
        let comma = Token(TokenKind.COMMA).addPosition(1, 2, 3)
        node.comma = comma
        @Expect(node.comma == comma, true)
        var e = @ExpectThrows[ASTException](node.comma = Token(TokenKind.IDENTIFIER, "value"))
        @Expect(e?.message, Some("Illegal token kind: expected '${TokenKind.COMMA}', got '${TokenKind.IDENTIFIER}'."))
        @Expect(node.comma == comma, true)
        var e2 = @ExpectThrows[ASTException](node.comma = Token(TokenKind.ADD))
        @Expect(e2?.message, Some("Illegal token kind: expected '${TokenKind.COMMA}', got '${TokenKind.ADD}'."))
        @Expect(node.comma == comma, true)
        var e3 = @ExpectThrows[ASTException](node.comma = Token())
        @Expect(e3?.message, Some("Illegal token kind: expected '${TokenKind.COMMA}', got '${TokenKind.ILLEGAL}'."))
        @Expect(node.comma == comma, true)
    }
}
