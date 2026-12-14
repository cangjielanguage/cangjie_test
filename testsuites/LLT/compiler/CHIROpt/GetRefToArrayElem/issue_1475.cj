/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// Regression for cangjie_compiler #1475: 数组引用跨闭包后丢失捕获初始化.
// EXEC: %compiler %cmp_opt -O0 %f -o %output
// EXEC: %run %output | compare %f
// EXEC: %compiler %cmp_opt -O2 %f -o %output
// EXEC: %run %output | compare %f
// ASSERT: scan-full 100\n

struct Pair {
    let x: Int64
    let y: Int64
    init(x: Int64, y: Int64) {
        this.x = x
        this.y = y
    }
}

func deferSum(p: Pair): () -> Int64 {
    return { => p.x + p.y }
}

main() {
    let arr = [Pair(42, 58)]
    let f = deferSum(arr[0])
    println(f())
}
