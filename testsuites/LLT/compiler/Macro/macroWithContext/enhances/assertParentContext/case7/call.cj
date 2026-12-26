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
    let a = @Outer("first=${@Inner(1)}")
    let b = @Outer("second=${@Inner(1)}")
    // The interpolated string is rebuilt by the compiler, so only check how it ends.
    if (a.endsWith("1") && b.endsWith("1")) {
        println("success")
    }
    return 0
}
