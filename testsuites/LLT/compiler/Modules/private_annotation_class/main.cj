// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0

// Regression: the private annotation class P is referenced only by the
// compile-time visible annotation @!P on the public func f. Before the fix P
// keeps an unfilled declaration slot in the .cjo, so the second compile cannot
// load the library.

// DEPENDENCE: lib.cj
// EXEC-0: %compiler %noColor %compile_lib_opt lib.cj -o lib.%middle
// EXEC-0: %compiler %noColor %f lib.%middle -o %output
// RUN: %run %output 2>&1 | compare %f

import lib.*

main(): Unit {
    println(f())
}

/* SCAN
1
*/
