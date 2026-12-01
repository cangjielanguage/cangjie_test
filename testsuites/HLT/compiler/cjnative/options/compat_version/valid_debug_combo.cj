// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// Intent: 验证兼容模式与 -g 调试验出组合

// LEVEL: 0

// Compat mode works together with debug output at -O0.
// EXEC:%compiler %cmp_opt --compat-version 1.3 -g %n.cj -o %output
// RUN-EXEC:%run %run_opt %output %run_args | compare %f
// ASSERT: scan compat ok

main() {
    println("compat ok")
    return 0
}
