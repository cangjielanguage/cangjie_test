// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %f -o %output
// EXEC: %run %run_opt %output %run_args | compare %f

func choose<T>(xs: Array<Option<T>>): Int64 {
    xs.size
}

func choose(a: Option<Int64>, b: Option<Int64>): String {
    "string"
}

func pick<T>(xs: Array<Option<T>>): T {
    xs[1].getOrThrow()
}

func pick(a: Option<Int64>, b: Option<Int64>): String {
    "string"
}

main() {
    let first: Int64 = choose(None, Some<Int64>(1))
    println(first)
    let second: Int64 = pick(None, Some(1))
    println(second)
}

/* SCAN
2
1
*/
