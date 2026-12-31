// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: %n.expect.out
// EXEC: %compiler %cmp_opt %f -o %output
// EXEC: %run %run_opt %output > %n.%realOut 2>&1
// EXEC: %diff %n.expect.out %n.%realOut

// Companion guard for issue 1689: @OverflowWrapping on a trailing closure
// must keep taking the NUMERIC_OVERFLOW branch of ParseTrailingClosureExpr
// (now without the early break) so the lambda keeps the overflow strategy
// and wraps instead of throwing.

import std.ast.*

func wrap(f: () -> Int64): Int64 {
    return f()
}

main(): Int64 {
    let trailAst = parseExpr(quote(wrap() @OverflowWrapping { x => x }))
    if (!(trailAst is TrailingClosureExpr)) {
        println("TRAILING-OVERFLOW-FAIL: expected TrailingClosureExpr")
        return 1
    }
    let v = wrap() @OverflowWrapping { => Int64.Max + 1 }
    println("TRAILING-OVERFLOW-${v == Int64.Min}")
    return 0
}
