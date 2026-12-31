// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: %n.expect.out
// EXEC: %compiler %cmp_opt %f -o %output
// EXEC: %run %run_opt %output > %n.%realOut 2>&1
// EXEC: %diff %n.expect.out %n.%realOut

// Guard for issue 1689: ParseTrailingClosureExpr must recognize
// @EnsurePreparedToMock and mark the trailing closure lambda as
// MOCK_SUPPORTED, matching an explicitly passed lambda. Before the fix the
// annotation was silently ignored on the trailing closure, so rendering the
// AST (or reparsing it) lost @EnsurePreparedToMock.

import std.ast.*

main(): Int64 {
    let argAst = parseExpr(quote(wrap(@EnsurePreparedToMock { x => x })))
    if (!(argAst is CallExpr) ||
        !argAst.toTokens().toString().contains("@EnsurePreparedToMock")) {
        println("TRAILING-MOCK-FAIL: argument lambda lost annotation")
        return 1
    }
    let trailAst = parseExpr(quote(wrap() @EnsurePreparedToMock { x => x }))
    if (!(trailAst is TrailingClosureExpr)) {
        println("TRAILING-MOCK-FAIL: expected TrailingClosureExpr")
        return 1
    }
    let trailToks = trailAst.toTokens()
    if (!trailToks.toString().contains("@EnsurePreparedToMock")) {
        println("TRAILING-MOCK-FAIL: trailing closure dropped annotation")
        return 1
    }
    if (!parseExpr(trailToks).toTokens().toString().contains("@EnsurePreparedToMock")) {
        println("TRAILING-MOCK-FAIL: reparsed trailing closure dropped annotation")
        return 1
    }
    println("TRAILING-MOCK-OK")
    return 0
}
