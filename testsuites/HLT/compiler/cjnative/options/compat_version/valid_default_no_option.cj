// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// Intent: 验证未指定 --compat-version 时保持默认行为

// LEVEL: 0

// Without --compat-version the compiler keeps the default behavior.
// EXEC:%compiler %cmp_opt %n.cj -o %output
// RUN-EXEC:%run %run_opt %output %run_args | compare %f
// ASSERT: scan default ok
// ASSERT: scan-not --compat-version

main() {
    println("default ok")
    return 0
}
