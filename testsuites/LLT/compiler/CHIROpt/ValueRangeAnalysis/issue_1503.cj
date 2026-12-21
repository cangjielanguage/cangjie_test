/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// Regression for cangjie_compiler #1503: 无符号减法的符号偏移越过可表示范围.
// EXEC: %compiler %cmp_opt -O0 %f -o %output
// EXEC: %run %output 250 1 | compare %f
// EXEC: %compiler %cmp_opt -O2 %f -o %output
// EXEC: %run %output 250 1 | compare %f
// ASSERT: scan-full RESULT=111\n

import std.convert.*

func kernel(a: UInt8, cb: Bool): Int64 {
    let b: UInt8 = if (cb) { 200u8 } else { 201u8 }
    let c: UInt8 = a - b
    if (c < a) {
        return 111
    }
    return 222
}

main(args: Array<String>): Int64 {
    let a = UInt8(Int64.parse(args[0]))
    let cb = Int64.parse(args[1]) != 0
    println("RESULT=${kernel(a, cb)}")
    return 0
}
