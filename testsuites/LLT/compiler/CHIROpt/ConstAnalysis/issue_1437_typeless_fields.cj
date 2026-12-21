/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// Synthetic tuple fields can be evicted from the bounded analysis state pool.
// EXEC: %compiler %cmp_opt -j1 -O0 %f -o %output
// EXEC: %run %output | compare %f
// EXEC: %compiler %cmp_opt -j1 -O2 %f -o %output
// EXEC: %run %output | compare %f
// ASSERT: scan-full numbers=185, refs=-17\n

class Box {
    let n: Int64
    init(n: Int64) { this.n = n }
}

func numbers(value: Int64): (
    Int64, Int64, Int64, Int64, Int64, Int64, Int64, Int64, Int64, Int64,
    Int64, Int64, Int64, Int64, Int64, Int64, Int64, Int64, Int64, Int64,
    Int64, Int64, Int64, Int64, Int64, Int64, Int64, Int64, Int64, Int64,
    Int64, Int64, Int64, Int64, Int64, Int64, Int64, Int64, Int64, Int64,
    Int64, Int64, Int64, Int64, Int64, Int64, Int64, Int64, Int64, Int64,
    Int64, Int64, Int64, Int64, Int64, Int64, Int64, Int64, Int64, Int64,
    Int64, Int64, Int64, Int64, Int64, Int64, Int64, Int64, Int64, Int64,
    Int64, Int64, Int64, Int64, Int64, Int64, Int64, Int64, Int64, Int64,
    Int64, Int64, Int64, Int64, Int64, Int64, Int64, Int64, Int64, Int64,
    Int64, Int64, Int64, Int64, Int64, Int64, Int64, Int64, Int64, Int64,
    Int64, Int64, Int64, Int64, Int64, Int64, Int64, Int64, Int64, Int64,
    Int64, Int64, Int64, Int64, Int64, Int64, Int64, Int64, Int64, Int64,
    Int64, Int64, Int64, Int64, Int64, Int64, Int64, Int64, Int64, Int64,
    Int64, Int64, Int64, Int64, Int64, Int64, Int64, Int64, Int64, Int64,
    Int64, Int64, Int64, Int64, Int64, Int64, Int64, Int64, Int64, Int64
) {
    return (
        value, value, value, value, value, value, value, value, value, value,
        value, value, value, value, value, value, value, value, value, value,
        value, value, value, value, value, value, value, value, value, value,
        value, value, value, value, value, value, value, value, value, value,
        value, value, value, value, value, value, value, value, value, value,
        value, value, value, value, value, value, value, value, value, value,
        value, value, value, value, value, value, value, value, value, value,
        value, value, value, value, value, value, value, value, value, value,
        value, value, value, value, value, value, value, value, value, value,
        value, value, value, value, value, value, value, value, value, value,
        value, value, value, value, value, value, value, value, value, value,
        value, value, value, value, value, value, value, value, value, value,
        value, value, value, value, value, value, value, value, value, value,
        value, value, value, value, value, value, value, value, value, value,
        value, value, value, value, value, value, value, value, value, value
    )
}

func refs(value: Box): (
    Box, Box, Box, Box, Box, Box, Box, Box, Box, Box,
    Box, Box, Box, Box, Box, Box, Box, Box, Box, Box,
    Box, Box, Box, Box, Box, Box, Box, Box, Box, Box,
    Box, Box, Box, Box, Box, Box, Box, Box, Box, Box,
    Box, Box, Box, Box, Box, Box, Box, Box, Box, Box,
    Box, Box, Box, Box, Box, Box, Box, Box, Box, Box,
    Box, Box, Box, Box, Box, Box, Box, Box, Box, Box,
    Box, Box, Box, Box, Box, Box, Box, Box, Box, Box,
    Box, Box, Box, Box, Box, Box, Box, Box, Box, Box,
    Box, Box, Box, Box, Box, Box, Box, Box, Box, Box,
    Box, Box, Box, Box, Box, Box, Box, Box, Box, Box,
    Box, Box, Box, Box, Box, Box, Box, Box, Box, Box,
    Box, Box, Box, Box, Box, Box, Box, Box, Box, Box,
    Box, Box, Box, Box, Box, Box, Box, Box, Box, Box,
    Box, Box, Box, Box, Box, Box, Box, Box, Box, Box
) {
    return (
        value, value, value, value, value, value, value, value, value, value,
        value, value, value, value, value, value, value, value, value, value,
        value, value, value, value, value, value, value, value, value, value,
        value, value, value, value, value, value, value, value, value, value,
        value, value, value, value, value, value, value, value, value, value,
        value, value, value, value, value, value, value, value, value, value,
        value, value, value, value, value, value, value, value, value, value,
        value, value, value, value, value, value, value, value, value, value,
        value, value, value, value, value, value, value, value, value, value,
        value, value, value, value, value, value, value, value, value, value,
        value, value, value, value, value, value, value, value, value, value,
        value, value, value, value, value, value, value, value, value, value,
        value, value, value, value, value, value, value, value, value, value,
        value, value, value, value, value, value, value, value, value, value,
        value, value, value, value, value, value, value, value, value, value
    )
}

func numberFields(c: Bool, value: Int64): Int64 {
    var acc: Int64 = 0
    // More than 300 CFG blocks select the bounded constant-analysis pool.
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    return numbers(value)[0] * 2 + acc
}

func refFields(c: Bool, value: Box): Int64 {
    var acc: Int64 = 0
    // More than 300 CFG blocks select the bounded constant-analysis pool.
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    if (c) { acc += 1 } else { acc -= 1 }
    return refs(value)[0].n * 2 + acc
}

main() { println("numbers=${numberFields(true, 42)}, refs=${refFields(false, Box(42))}") }
