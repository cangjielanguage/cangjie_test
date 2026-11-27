// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// Intent: 验证大于 99 的版本段被拒绝而非溢出

// LEVEL: 0

// Version numbers greater than 99 are rejected instead of overflowing.
// EXEC-PIPE-1: %compiler %cmp_opt --compat-version 100.0 %f -o %output 2>&1 | compare %f
// EXEC-PIPE-1: %compiler %cmp_opt --compat-version=1.100 %f -o %output 2>&1 | compare %f
// ASSERT: scan invalid compat version, supported compatible versions: [1.3]

main() {
    return 0
}
