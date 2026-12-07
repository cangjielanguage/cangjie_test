// Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// Intent: 验证高于当前支持范围的新版本被拒绝

// LEVEL: 0

// A version newer than any supported one is rejected.
// EXEC-PIPE-1: %compiler %cmp_opt --diagnostic-format=noColor %f --compat-version 99.0 -o %output 2>&1 | compare %f
// ASSERT: scan invalid compat version, supported compatible versions: [1.3]

main() {
    return 0
}
