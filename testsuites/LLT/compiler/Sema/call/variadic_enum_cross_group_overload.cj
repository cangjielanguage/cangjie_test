// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %f -o %output
// EXEC: %run %run_opt %output %run_args | compare %f

func pick<T>(xs: Array<Option<T>>): Int64 {
    100 + xs.size
}

func pick(_: Option<Any>, rest: Array<Option<Any>>): Int64 {
    200 + rest.size
}

func reversed(_: Option<Any>, rest: Array<Option<Any>>): Int64 {
    200 + rest.size
}

func reversed<T>(xs: Array<Option<T>>): Int64 {
    100 + xs.size
}

main() {
    let value: Option<Any> = Option<Any>.Some(1)
    let a: Int64 = pick(value, value, (Option.None))
    let b: Int64 = reversed(value, value, (Option.None))
    println(a)
    println(b)
}

/* SCAN
202
202
*/
