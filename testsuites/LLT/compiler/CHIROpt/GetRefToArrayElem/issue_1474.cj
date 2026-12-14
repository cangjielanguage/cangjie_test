/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// Regression for cangjie_compiler #1474: 数组按值读取被改成延迟的引用读取.
// EXEC: %compiler %cmp_opt -O0 %f -o %output
// EXEC: %run %output | compare %f
// EXEC: %compiler %cmp_opt -O2 %f -o %output
// EXEC: %run %output | compare %f
// ASSERT: scan-full 1\n

struct Pair {
    var x: Int64
    var y: Int64
    init(x: Int64, y: Int64) {
        this.x = x
        this.y = y
    }
}

func overwrite(arr: Array<Pair>): Int64 {
    arr[0] = Pair(999, 888)
    return 0
}

func readX(p: Pair, dummy: Int64): Int64 {
    return p.x
}

main() {
    let arr = [Pair(1, 2)]
    println(readX(arr[0], overwrite(arr)))
}
