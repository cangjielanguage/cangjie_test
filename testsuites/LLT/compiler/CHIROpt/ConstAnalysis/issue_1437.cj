/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// Regression for cangjie_compiler #1437: 状态池淘汰后保留陈旧常量.
// EXEC: %compiler %cmp_opt -O0 %f -o %output
// EXEC: %run %output 42 | compare %f
// EXEC: %compiler %cmp_opt -O2 %f -o %output
// EXEC: %run %output 42 | compare %f
// ASSERT: scan-full result = -562\n

import std.env.*
import std.convert.*

struct Holder {
    var e: Int64 = 0
}

func trigger(c: Bool, p: Int64): Int64 {
    var acc: Int64 = 0
    if (c) { acc = acc + 1 } else { acc = acc - 1 }
    if (c) { acc = acc + 2 } else { acc = acc - 2 }
    if (c) { acc = acc + 3 } else { acc = acc - 3 }
    if (c) { acc = acc + 4 } else { acc = acc - 4 }
    if (c) { acc = acc + 5 } else { acc = acc - 5 }
    if (c) { acc = acc + 6 } else { acc = acc - 6 }
    if (c) { acc = acc + 7 } else { acc = acc - 7 }
    if (c) { acc = acc + 1 } else { acc = acc - 2 }
    if (c) { acc = acc + 2 } else { acc = acc - 3 }
    if (c) { acc = acc + 3 } else { acc = acc - 4 }
    if (c) { acc = acc + 4 } else { acc = acc - 5 }
    if (c) { acc = acc + 5 } else { acc = acc - 1 }
    if (c) { acc = acc + 6 } else { acc = acc - 2 }
    if (c) { acc = acc + 7 } else { acc = acc - 3 }
    if (c) { acc = acc + 1 } else { acc = acc - 4 }
    if (c) { acc = acc + 2 } else { acc = acc - 5 }
    if (c) { acc = acc + 3 } else { acc = acc - 1 }
    if (c) { acc = acc + 4 } else { acc = acc - 2 }
    if (c) { acc = acc + 5 } else { acc = acc - 3 }
    if (c) { acc = acc + 6 } else { acc = acc - 4 }
    if (c) { acc = acc + 7 } else { acc = acc - 5 }
    if (c) { acc = acc + 1 } else { acc = acc - 1 }
    if (c) { acc = acc + 2 } else { acc = acc - 2 }
    if (c) { acc = acc + 3 } else { acc = acc - 3 }
    if (c) { acc = acc + 4 } else { acc = acc - 4 }
    if (c) { acc = acc + 5 } else { acc = acc - 5 }
    if (c) { acc = acc + 6 } else { acc = acc - 6 }
    if (c) { acc = acc + 7 } else { acc = acc - 7 }
    if (c) { acc = acc + 1 } else { acc = acc - 1 }
    if (c) { acc = acc + 2 } else { acc = acc - 2 }
    if (c) { acc = acc + 3 } else { acc = acc - 3 }
    if (c) { acc = acc + 4 } else { acc = acc - 4 }
    if (c) { acc = acc + 5 } else { acc = acc - 5 }
    if (c) { acc = acc + 6 } else { acc = acc - 6 }
    if (c) { acc = acc + 7 } else { acc = acc - 7 }
    if (c) { acc = acc + 1 } else { acc = acc - 1 }
    if (c) { acc = acc + 2 } else { acc = acc - 2 }
    if (c) { acc = acc + 3 } else { acc = acc - 3 }
    if (c) { acc = acc + 4 } else { acc = acc - 4 }
    if (c) { acc = acc + 5 } else { acc = acc - 5 }
    if (c) { acc = acc + 6 } else { acc = acc - 6 }
    if (c) { acc = acc + 7 } else { acc = acc - 7 }
    if (c) { acc = acc + 1 } else { acc = acc - 1 }
    if (c) { acc = acc + 2 } else { acc = acc - 2 }
    if (c) { acc = acc + 3 } else { acc = acc - 3 }
    if (c) { acc = acc + 4 } else { acc = acc - 4 }
    if (c) { acc = acc + 5 } else { acc = acc - 5 }
    if (c) { acc = acc + 6 } else { acc = acc - 6 }
    if (c) { acc = acc + 7 } else { acc = acc - 7 }
    if (c) { acc = acc + 1 } else { acc = acc - 1 }
    if (c) { acc = acc + 2 } else { acc = acc - 2 }
    if (c) { acc = acc + 3 } else { acc = acc - 3 }
    if (c) { acc = acc + 4 } else { acc = acc - 4 }
    if (c) { acc = acc + 5 } else { acc = acc - 5 }
    if (c) { acc = acc + 6 } else { acc = acc - 6 }
    if (c) { acc = acc + 7 } else { acc = acc - 7 }
    if (c) { acc = acc + 1 } else { acc = acc - 1 }
    if (c) { acc = acc + 2 } else { acc = acc - 2 }
    if (c) { acc = acc + 3 } else { acc = acc - 3 }
    if (c) { acc = acc + 4 } else { acc = acc - 4 }
    if (c) { acc = acc + 5 } else { acc = acc - 5 }
    if (c) { acc = acc + 6 } else { acc = acc - 6 }
    if (c) { acc = acc + 7 } else { acc = acc - 7 }
    if (c) { acc = acc + 1 } else { acc = acc - 1 }
    if (c) { acc = acc + 2 } else { acc = acc - 2 }
    if (c) { acc = acc + 3 } else { acc = acc - 3 }
    if (c) { acc = acc + 4 } else { acc = acc - 4 }
    if (c) { acc = acc + 5 } else { acc = acc - 5 }
    if (c) { acc = acc + 6 } else { acc = acc - 6 }
    if (c) { acc = acc + 7 } else { acc = acc - 7 }
    if (c) { acc = acc + 1 } else { acc = acc - 1 }
    if (c) { acc = acc + 2 } else { acc = acc - 2 }
    if (c) { acc = acc + 3 } else { acc = acc - 3 }
    if (c) { acc = acc + 4 } else { acc = acc - 4 }
    if (c) { acc = acc + 5 } else { acc = acc - 5 }
    if (c) { acc = acc + 6 } else { acc = acc - 6 }
    if (c) { acc = acc + 7 } else { acc = acc - 7 }
    if (c) { acc = acc + 1 } else { acc = acc - 1 }
    if (c) { acc = acc + 2 } else { acc = acc - 2 }
    if (c) { acc = acc + 3 } else { acc = acc - 3 }
    if (c) { acc = acc + 4 } else { acc = acc - 4 }
    if (c) { acc = acc + 5 } else { acc = acc - 5 }
    if (c) { acc = acc + 6 } else { acc = acc - 6 }
    if (c) { acc = acc + 7 } else { acc = acc - 7 }
    if (c) { acc = acc + 1 } else { acc = acc - 1 }
    if (c) { acc = acc + 2 } else { acc = acc - 2 }
    if (c) { acc = acc + 3 } else { acc = acc - 3 }
    if (c) { acc = acc + 4 } else { acc = acc - 4 }
    if (c) { acc = acc + 5 } else { acc = acc - 5 }
    if (c) { acc = acc + 6 } else { acc = acc - 6 }
    if (c) { acc = acc + 7 } else { acc = acc - 7 }
    if (c) { acc = acc + 1 } else { acc = acc - 1 }
    if (c) { acc = acc + 2 } else { acc = acc - 2 }
    if (c) { acc = acc + 3 } else { acc = acc - 3 }
    if (c) { acc = acc + 4 } else { acc = acc - 4 }
    if (c) { acc = acc + 5 } else { acc = acc - 5 }
    if (c) { acc = acc + 6 } else { acc = acc - 6 }
    if (c) { acc = acc + 7 } else { acc = acc - 7 }
    if (c) { acc = acc + 1 } else { acc = acc - 1 }
    if (c) { acc = acc + 2 } else { acc = acc - 2 }
    if (c) { acc = acc + 3 } else { acc = acc - 3 }
    if (c) { acc = acc + 4 } else { acc = acc - 4 }
    if (c) { acc = acc + 5 } else { acc = acc - 5 }
    if (c) { acc = acc + 6 } else { acc = acc - 6 }
    if (c) { acc = acc + 7 } else { acc = acc - 7 }
    if (c) { acc = acc + 1 } else { acc = acc - 1 }
    if (c) { acc = acc + 2 } else { acc = acc - 2 }
    if (c) { acc = acc + 3 } else { acc = acc - 3 }
    if (c) { acc = acc + 4 } else { acc = acc - 4 }
    if (c) { acc = acc + 5 } else { acc = acc - 5 }
    if (c) { acc = acc + 6 } else { acc = acc - 6 }
    if (c) { acc = acc + 7 } else { acc = acc - 7 }
    if (c) { acc = acc + 1 } else { acc = acc - 1 }
    if (c) { acc = acc + 2 } else { acc = acc - 2 }
    if (c) { acc = acc + 3 } else { acc = acc - 3 }
    if (c) { acc = acc + 4 } else { acc = acc - 4 }
    if (c) { acc = acc + 5 } else { acc = acc - 5 }
    if (c) { acc = acc + 6 } else { acc = acc - 6 }
    if (c) { acc = acc + 7 } else { acc = acc - 7 }
    if (c) { acc = acc + 1 } else { acc = acc - 1 }
    if (c) { acc = acc + 2 } else { acc = acc - 2 }
    if (c) { acc = acc + 3 } else { acc = acc - 3 }
    if (c) { acc = acc + 4 } else { acc = acc - 4 }
    if (c) { acc = acc + 5 } else { acc = acc - 5 }
    if (c) { acc = acc + 6 } else { acc = acc - 6 }
    if (c) { acc = acc + 7 } else { acc = acc - 7 }
    if (c) { acc = acc + 1 } else { acc = acc - 1 }
    if (c) { acc = acc + 2 } else { acc = acc - 2 }
    if (c) { acc = acc + 3 } else { acc = acc - 3 }
    if (c) { acc = acc + 4 } else { acc = acc - 4 }
    if (c) { acc = acc + 5 } else { acc = acc - 5 }
    if (c) { acc = acc + 6 } else { acc = acc - 6 }
    if (c) { acc = acc + 7 } else { acc = acc - 7 }
    if (c) { acc = acc + 1 } else { acc = acc - 1 }
    if (c) { acc = acc + 2 } else { acc = acc - 2 }
    if (c) { acc = acc + 3 } else { acc = acc - 3 }
    if (c) { acc = acc + 4 } else { acc = acc - 4 }
    if (c) { acc = acc + 5 } else { acc = acc - 5 }
    if (c) { acc = acc + 6 } else { acc = acc - 6 }
    if (c) { acc = acc + 7 } else { acc = acc - 7 }
    if (c) { acc = acc + 1 } else { acc = acc - 1 }
    if (c) { acc = acc + 2 } else { acc = acc - 2 }
    if (c) { acc = acc + 3 } else { acc = acc - 3 }
    if (c) { acc = acc + 4 } else { acc = acc - 4 }
    if (c) { acc = acc + 5 } else { acc = acc - 5 }
    if (c) { acc = acc + 6 } else { acc = acc - 6 }
    if (c) { acc = acc + 7 } else { acc = acc - 7 }
    if (c) { acc = acc + 1 } else { acc = acc - 1 }
    if (c) { acc = acc + 2 } else { acc = acc - 2 }
    if (c) { acc = acc + 3 } else { acc = acc - 3 }
    if (c) { acc = acc + 4 } else { acc = acc - 4 }
    if (c) { acc = acc + 5 } else { acc = acc - 5 }
    if (c) { acc = acc + 6 } else { acc = acc - 6 }
    if (c) { acc = acc + 7 } else { acc = acc - 7 }
    var h = Holder()
    h.e = 0
    let sanity = h.e
    h.e = p
    return h.e + sanity + acc
}

main(): Int64 {
    let args = getCommandLine()
    let p = Int64.parse(args[1].toString())
    let r = trigger(p > 1000, p)
    println("result = ${r}")
    return 0
}
