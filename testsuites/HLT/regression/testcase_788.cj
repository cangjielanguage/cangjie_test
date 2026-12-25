/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 1
// Regression for https://gitcode.com/Cangjie/cangjie_compiler/issues/1501
// Type argument of VArray<Box<T>, $2> used to be dropped when instantiating
// the generic return type, causing false 'mismatched types'.
// EXEC: %compiler %cmp_opt %f -o %output
// RUN-EXEC-PIPE: %run %run_opt %output %run_args 2>&1 | compare %f
// ASSERT: scan 14

struct Box<T> {
    var v: Int64 = 0
    init(x: Int64) { v = x }
}

func pair<T>(): VArray<Box<T>, $2> {
    let b = Box<T>(7)
    return [b, b]
}

main(): Int64 {
    let a: VArray<Box<Int64>, $2> = pair<Int64>()
    println(a[0].v + a[1].v)
    0
}
