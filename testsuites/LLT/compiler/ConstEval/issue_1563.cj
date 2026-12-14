/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// Regression for cangjie_compiler #1563: 常量引用物化破坏对象同一性.
// EXEC: %compiler %cmp_opt -O0 %f -o %output
// EXEC: %run %output | compare %f
// EXEC: %compiler %cmp_opt -O2 %f -o %output
// EXEC: %run %output | compare %f
// ASSERT: scan-full const tuple refEq(b[0], b[1]): true\nconst refEq(a, b[0]): true\nrt tuple refEq(rb[0], rb[1]): true\nrt refEq(ra, rb[0]): true\n

class C {
    let v: Int64
    const init(v: Int64) { this.v = v }
}

const a = C(1)
const b = (a, a)

main() {
    let ra = C(1)
    let rb = (ra, ra)
    println("const tuple refEq(b[0], b[1]): ${refEq(b[0], b[1])}")
    println("const refEq(a, b[0]): ${refEq(a, b[0])}")
    println("rt tuple refEq(rb[0], rb[1]): ${refEq(rb[0], rb[1])}")
    println("rt refEq(ra, rb[0]): ${refEq(ra, rb[0])}")
}
