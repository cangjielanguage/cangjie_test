/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// Regression for #1438: retain defined wrapping and saturating division results.
// EXEC: %compiler %cmp_opt -O0 %f -o %output
// EXEC: %run %output 1 | compare %f --assert_flag=ASSERT_OVERFLOW
// EXEC: %run %output 0 | compare %f --assert_flag=ASSERT_NORMAL
// EXEC: %compiler %cmp_opt -O1 %f -o %output
// EXEC: %run %output 1 | compare %f --assert_flag=ASSERT_OVERFLOW
// EXEC: %run %output 0 | compare %f --assert_flag=ASSERT_NORMAL
// EXEC: %compiler %cmp_opt -O2 %f -o %output
// EXEC: %run %output 1 | compare %f --assert_flag=ASSERT_OVERFLOW
// EXEC: %run %output 0 | compare %f --assert_flag=ASSERT_NORMAL
// EXEC: %compiler %cmp_opt -Os %f -o %output
// EXEC: %run %output 1 | compare %f --assert_flag=ASSERT_OVERFLOW
// EXEC: %run %output 0 | compare %f --assert_flag=ASSERT_NORMAL
// EXEC: %compiler %cmp_opt -Oz %f -o %output
// EXEC: %run %output 1 | compare %f --assert_flag=ASSERT_OVERFLOW
// EXEC: %run %output 0 | compare %f --assert_flag=ASSERT_NORMAL
// ASSERT_OVERFLOW: scan-full WRAP=-128 SAT=127\n
// ASSERT_NORMAL: scan-full WRAP=64 SAT=64\n

import std.convert.*

@OverflowWrapping
func divWrap(cond: Bool): Int8 {
    let a: Int8 = -128i8
    let b: Int8 = if (cond) { -1i8 } else { -2i8 }
    return a / b
}

@OverflowSaturating
func divSat(cond: Bool): Int8 {
    let a: Int8 = -128i8
    let b: Int8 = if (cond) { -1i8 } else { -2i8 }
    return a / b
}

main(args: Array<String>): Int64 {
    let cond = Int64.parse(args[0]) != 0
    println("WRAP=${divWrap(cond)} SAT=${divSat(cond)}")
    return 0
}
