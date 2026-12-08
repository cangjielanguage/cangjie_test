// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

macro package global_func_tilde_modal_macro

import std.ast.*

func roundTrip(input: Tokens): Tokens {
    let decl = (parseDecl(input) as FuncDecl).getOrThrow()
    if (decl.modal.mode != ASTMode.MODAL_NOT) {
        throw Exception("Expected explicit @~local function mode")
    }
    let tokens = decl.toTokens()
    let program = parseProgram(tokens)
    let reparsed = (program.decls[0] as FuncDecl).getOrThrow()
    if (reparsed.modal.mode != ASTMode.MODAL_NOT) {
        throw Exception("Function mode lost during round trip")
    }
    program.toTokens()
}

public macro RoundTrip(input: Tokens): Tokens {
    roundTrip(input)
}

public macro LexGlobal(_: Tokens): Tokens {
    roundTrip(cangjieLex("@~local func lexed(x: Int64): Int64 { x + 1 }"))
}
