/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// Regression for cangjie_compiler #1438: wrapping 除法范围排除了合法结果.
// EXEC: %compiler %cmp_opt -O0 %f -o %output
// EXEC: %run %output -9223372036854775808 | compare %f
// EXEC: %compiler %cmp_opt -O2 %f -o %output
// EXEC: %run %output -9223372036854775808 | compare %f
// ASSERT: scan-full d = -9223372036854775808\nTRUE-ARM: d == Int64.Min\n

import std.env.*
import std.convert.*

@OverflowWrapping
main(): Int64 {
    let args = getCommandLine()
    let x = Int64.parse(args[1].toString())
    let d = x / (-1)
    println("d = ${d}")
    if (d == -9223372036854775808) {        // 与 Int64.Min 比较
        println("TRUE-ARM: d == Int64.Min")
    } else {
        println("FALSE-ARM: d != Int64.Min")
    }
    return 0
}
