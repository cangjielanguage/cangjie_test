// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: %n.expect.out
// EXEC: %compiler %cmp_opt %f -o %output
// EXEC: %run %run_opt %output > %n.%realOut 2>&1
// EXEC: %diff %n.expect.out %n.%realOut

// Guard for issue 1678: ParseMacroCallIdentifier must keep the raw text
// (backticks) of a raw identifier in a qualified macro call name. Before the
// fix the AST rendered @p.`func`(x) as @p.func(x), dropping the backticks and
// causing reparse to fail because `func` is a keyword; after the fix the
// backticks survive rendering and reparsing.

import std.ast.*

main(): Int64 {
    let ast = parseExpr(quote(@p.`func`(x)))
    let rendered = ast.toTokens().toString().trimAscii()
    println("expr=" + rendered)
    if (rendered != "@p.`func`(x)") {
        println("QUALIFIED-RAW-MACRO-FAIL: backticks dropped")
        return 1
    }
    try {
        parseExpr(ast.toTokens())
        println("reparse=OK")
    } catch (ex: Exception) {
        println("reparse=FAIL")
        return 1
    }
    let ast2 = parseExpr(quote(@a.b.`func`(x, y)))
    let rendered2 = ast2.toTokens().toString().trimAscii()
    println("expr2=" + rendered2)
    if (rendered2 != "@a.b.`func`(x, y)") {
        println("QUALIFIED-RAW-MACRO-FAIL: qualified backticks dropped")
        return 1
    }
    println("QUALIFIED-RAW-MACRO-OK")
    return 0
}
