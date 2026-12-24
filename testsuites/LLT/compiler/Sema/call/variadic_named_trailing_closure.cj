// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %f -o %output
// EXEC: %run %output | compare %f

func f(a: Int64, rest: Array<Int64>, g!: (Int64) -> Int64, h!: (Int64) -> Int64): Int64 {
    a + rest.size + g(1) + h(2)
}

func g6(a: Int64, rest: Array<Int64>, z!: Int64, f!: (Int64) -> Int64): Int64 {
    a + rest.size + z + f(0)
}

main(): Int64 {
    println(f(1, 2, g: { i => i }) { j => j })
    println(g6(1, [2], z: 5) { x => x * 10 })
    println(g6(1, 2, z: 5) { x => x * 10 })
    return 0
}

// ASSERT: scan 5
// ASSERT: scan-2 7
