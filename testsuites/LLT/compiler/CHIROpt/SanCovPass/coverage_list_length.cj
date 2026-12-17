// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: coverage_hook.c
// EXEC: %clang -c coverage_hook.c -o coverage_hook.o
// EXEC: %compiler -O0 --sanitizer-coverage-trace-memcmp %f coverage_hook.o -o %output
// EXEC-PIPE: %run %run_opt %output %run_args | compare %f

import std.collection.*
main() {
    let left = ArrayList<Int64>()
    let right = ArrayList<Int64>()
    left.add(10)
    left.add(20)
    left.add(30)
    right.add(10)
    println(left == right)
    println(right == left)
    println(left == ArrayList<Int64>())
}

/* SCAN
TRACE:8
false
TRACE:8
false
TRACE:0
false
*/
