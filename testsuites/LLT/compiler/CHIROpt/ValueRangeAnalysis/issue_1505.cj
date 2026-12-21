/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// Regression for cangjie_compiler #1505: checked 转换被替换为常量后漏抛异常.
// EXEC: %compiler %cmp_opt -O0 %f -o %output
// EXEC: %run %output 0 | compare %f
// EXEC: %compiler %cmp_opt -O2 %f -o %output
// EXEC: %run %output 0 | compare %f
// ASSERT: scan-full CAUGHT_OVF_EXC\n

import std.convert.*

func castKernel(ca: Bool): UInt8 {
    let a: Int16 = if (ca) { 0i16 } else { -1i16 }
    return UInt8(a)
}

main(args: Array<String>): Int64 {
    let ca = Int64.parse(args[0]) != 0
    try {
        let r = castKernel(ca)
        println("NO_EXCEPTION val=${r}")
    } catch (e: OverflowException) {
        println("CAUGHT_OVF_EXC")
    }
    return 0
}
