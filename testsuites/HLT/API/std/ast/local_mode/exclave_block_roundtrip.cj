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

func tokenText(tokens: Tokens): String {
    var text = ""
    for (token in tokens) {
        if (token.kind != TokenKind.NL) { text += token.value }
    }
    text
}

class BlockCounter <: Visitor {
    public var blocks: Int64 = 0
    public override func visit(_: Block): Unit { blocks++ }
}

@Test
class Test_exclave_block_roundtrip {
    // block getter, setter, and a full token roundtrip: the replacement block
    // survives parsing, the visitor traverses it exactly once
    @TestCase
    func blockReplaceRoundtrip(): Unit {
        let expression = ExclaveExpr(cangjieLex("exclave { 1 }"))
        @Expect(tokenText(expression.block.toTokens()), "{1}")
        let replacement = ExclaveExpr(cangjieLex("exclave { 2 }")).block
        expression.block = replacement
        @Expect(tokenText(expression.toTokens()), "exclave{2}")
        let roundtrip = ExclaveExpr(expression.toTokens())
        @Expect(tokenText(roundtrip.block.toTokens()), "{2}")
        let visitor = BlockCounter()
        roundtrip.traverse(visitor)
        @Expect(visitor.blocks, 1)
    }
}
