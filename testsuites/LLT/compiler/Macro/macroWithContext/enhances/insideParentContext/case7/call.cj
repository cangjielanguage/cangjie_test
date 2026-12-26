// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: define.cj
// EXEC: %compiler %cmp_macro define.cj
// EXEC: %run_macro %compiler %cmp_opt %f -Woff unused -o %output 2>&1 | compare %f
// EXEC: %run %run_opt %output %run_args
// ASSERT: scan success

import define.*

main(): Int64 {
    // Interpolated nested call: the parent context of @Inner is @Outer.
    let a = @Outer("${@Inner(1)}")
    // Directly nested call, used as the reference behavior.
    let b = @Outer(@Inner(1))
    // The enclosing macro does not match: the parent context must not be reported.
    let c = @Other("${@Inner(1)}")
    // Nested string interpolation: @Inner is still inside @Outer.
    let d = @Outer("${"${@Inner(1)}"}")
    println("interp=<${a.trimAscii()}> direct=${b} other=${c} nested=${d.trimAscii()}>")
    if (a.trimAscii() == "1" && b == 1 && c == "2" && d.trimAscii() == "1") {
        println("success")
    }
    return 0
}
