// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// Intent: 验证兼容模式与显式 --output-type=exe 组合

// LEVEL: 0

// Compatibility mode works with explicit --output-type=exe.
// EXEC: %compiler %cmp_opt --compat-version 1.3 --output-type=exe %f -o %output
// RUN-EXEC: %run %run_opt %output %run_args | compare %f
// ASSERT: scan compat ok

main() {
    println("compat ok")
    return 0
}
