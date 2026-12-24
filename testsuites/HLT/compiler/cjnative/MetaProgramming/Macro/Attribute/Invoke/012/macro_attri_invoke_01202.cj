/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 2
// DEPENDENCE: define_01202.cj
// EXEC: %compiler %cmp_macro define_01202.cj
// EXEC: %run_macro %compiler %cmp_opt %f -o %output
// RUN-EXEC-PIPE: %run %run_opt %output %run_macro_opt %run_args 2>&1 | compare %f

// Positive companion for issue #1655: an attribute macro that keeps the enum
// constructor still yields a valid enum with one constructor; the program
// compiles, runs and prints the marker.

package test

import define_01202.*

enum E {
    @Same A
}

main() {
    println("same_ok")
    return 0
}

// ASSERT: scan same_ok
