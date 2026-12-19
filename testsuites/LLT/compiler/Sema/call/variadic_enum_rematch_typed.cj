// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %f -o %output
// EXEC: %run %run_opt %output %run_args | compare %f

func f<T>(arr: Array<T>) {
    println(0)
}

func f<T>(x: Int64, arr: Array<T>) {
    println(1)
}

func f(x: Int64, arr: Array<Option<Int64>>) {
    println(5)
}

main() {
    f(Option<Int64>.None, Option<Int64>.None)
}

/* SCAN
0
*/
