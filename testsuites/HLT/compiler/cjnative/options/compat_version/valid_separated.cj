// Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// Intent: 验证 --compat-version <value> 的 separated 写法可编译运行

// LEVEL: 0

// Compile and run with `--compat-version <value>`.
// EXEC: %compiler %cmp_opt %f --compat-version 1.3 -o %output
// RUN-EXEC: %run %run_opt %output %run_args | compare %f
// ASSERT: scan compat ok

main() {
    println("compat ok")
    return 0
}
