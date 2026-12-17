// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: coverage_hook.c
// EXEC: %clang -c coverage_hook.c -o coverage_hook.o
// EXEC: %compiler -O0 --sanitizer-coverage-trace-memcmp %f coverage_hook.o -o %output
// EXEC-PIPE: %run %run_opt %output %run_args | compare %f

main() {
    let text = "test"
    let needle = "12"
    println(text.indexOf(needle) ?? -1)
}

/* SCAN
TRACE:2
-1
*/
