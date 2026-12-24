/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// Regression guard for issue #1662
// LEVEL: 2
// EXEC: %compiler %cmp_opt %f -o %output
// RUN-EXEC-PIPE: %run %run_opt %output | compare %f
// ASSERT: scan 42
// ASSERT: scan 3

import std.ast.*

func Token(x: Int64): Int64 {
    return x
}

main(): Int64 {
    let t1 = quote($(Token(42)))
    let t2 = quote($(Token(1) + Token(2)))
    println(t1.toString())
    println(t2.toString())
    if (t1.toString() != "42" || t2.toString() != "3") {
        return 1
    }
    return 0
}
