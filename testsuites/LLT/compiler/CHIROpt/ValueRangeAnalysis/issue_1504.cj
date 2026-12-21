/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// Regression for cangjie_compiler #1504: 包含 SMin 的多元素区间取负错误.
// EXEC: %compiler %cmp_opt -O0 %f -o %output
// EXEC: %run %output 0 1 | compare %f
// EXEC: %compiler %cmp_opt -O2 %f -o %output
// EXEC: %run %output 0 1 | compare %f
// ASSERT: scan-full RESULT=111\n

import std.convert.*

func kernel(ca: Bool, cb: Bool): Int64 {
    let a: Int64 = if (ca) { 0i64 } else { -1i64 }
    let b: Int64 = if (cb) { (-9223372036854775807i64 - 1i64) } else { 2i64 }
    let res: Int64 = a - b
    if (res < a) {
        return 999
    }
    return 111
}

main(args: Array<String>): Int64 {
    let ca = Int64.parse(args[0]) != 0
    let cb = Int64.parse(args[1]) != 0
    println("RESULT=${kernel(ca, cb)}")
    return 0
}
