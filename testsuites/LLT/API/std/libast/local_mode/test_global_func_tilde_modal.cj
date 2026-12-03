// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// EXEC: %compiler %local %f -o %output
// EXEC: %run %run_opt %output %run_args

import std.ast.*

func checkFunction(decl: Decl): Unit {
    let function = (decl as FuncDecl).getOrThrow()
    if (function.modal.mode != ASTMode.MODAL_NOT || function.modal.marker.kind != TokenKind.BITNOT) {
        throw Exception("Expected explicit @~local function mode")
    }
    let reparsed = (parseDecl(function.toTokens()) as FuncDecl).getOrThrow()
    if (reparsed.modal.mode != ASTMode.MODAL_NOT) {
        throw Exception("Function mode lost during round trip")
    }
}

main() {
    let code = "@~local func identity(x: Int64): Int64 { x }"
    checkFunction(parseDecl(cangjieLex(code)))
    checkFunction(FuncDecl(cangjieLex(code)))
    let program = parseProgram(cangjieLex(code))
    checkFunction(program.decls[0])
    checkFunction(parseProgram(program.toTokens()).decls[0])

    let packaged = parseProgram(cangjieLex("package p\n" + code))
    checkFunction(packaged.decls[0])
    checkFunction(parseProgram(packaged.toTokens()).decls[0])
}
