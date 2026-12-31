// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %enableEH %cmp_opt %f -o %output
// EXEC-PIPE-0: %run %set_stdx_path %output | compare %f
// ASSERT: scan-full handlers=1\n

import std.ast.*

main(): Unit {
    let input = quote(
        try {
            try (r = R()) {
                body()
            } catch (_: Exception) {
                caught()
            }
        } handle (_: Ask) {
            handled()
        } finally {
            cleanup()
        }
    )
    let output = parseExpr(input).toTokens()
    match (parseExpr(output)) {
        case t: TryExpr => println("handlers=${t.handlers.size}")
        case _ => println("not a try expression")
    }
}
