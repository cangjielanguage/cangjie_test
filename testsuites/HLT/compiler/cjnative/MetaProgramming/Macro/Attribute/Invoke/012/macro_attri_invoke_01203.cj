/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 2
// DEPENDENCE: define_01203.cj
// EXEC: %compiler %cmp_macro define_01203.cj
// EXEC: %run_macro %compiler %cmp_opt %f -o %output
// RUN-EXEC-PIPE: %run %run_opt %output %run_macro_opt %run_args 2>&1 | compare %f

// Companion guard for issue #1655: removing one constructor of a
// multi-constructor enum by an attribute macro that returns empty Tokens()
// is legal and must stay legal (the enum keeps the remaining constructors),
// so macro_expect_enum_constructor must not fire here. Successful compile,
// run and marker output pin this expectation; a regression would fail the
// compile step itself.

package test

import define_01203.*

enum E {
    @RemoveOne A |
    B |
    C
}

main() {
    println("remove_one_ok")
    return 0
}

// ASSERT: scan remove_one_ok
