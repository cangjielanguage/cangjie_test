// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// Both declaration orders select the non-generic variadic overload inside println.
// EXEC: %compiler %cmp_opt %f -o %output
// EXEC: %run %run_opt %output %run_args | compare %f

func f(xs: Array<Option<Any>>, witness!: Array<Int64>): Int64 {
    200 + xs.size
}

func f<T>(xs: Array<Option<T>>, witness!: Array<T>): Int64 {
    100 + xs.size
}

func g<T>(xs: Array<Option<T>>, witness!: Array<T>): Int64 {
    100 + xs.size
}

func g(xs: Array<Option<Any>>, witness!: Array<Int64>): Int64 {
    200 + xs.size
}

main() {
    println(f(None, Some(1), witness: [1]))
    println(g(None, Some(1), witness: [1]))
}

/* SCAN
202
202
*/
