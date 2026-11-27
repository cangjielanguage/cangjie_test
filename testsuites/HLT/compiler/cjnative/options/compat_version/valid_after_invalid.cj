// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// Intent: 验证非法失败后合法构建可正常进行且无残留

// LEVEL: 0

// A failed compat parse must not leave residue; a following valid build works.
// EXEC-1: %compiler %cmp_opt --diagnostic-format=noColor --compat-version 1.2 %n.cj -o %output
// EXEC: %compiler %cmp_opt --compat-version 1.3 %n.cj -o %output
// RUN-EXEC: %run %run_opt %output %run_args | compare %f
// ASSERT: scan compat ok

main() {
    println("compat ok")
    return 0
}
