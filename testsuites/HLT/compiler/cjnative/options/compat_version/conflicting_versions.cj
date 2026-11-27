// Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// Intent: 验证合法版本后指定另一个不受支持版本时构建失败

// LEVEL: 0

// Specifying a different (unsupported) version after a valid one fails.
// EXEC-PIPE-1: %compiler %cmp_opt --diagnostic-format=noColor %f --compat-version 1.3 --compat-version=1.4 -o %output 2>&1 | compare %f
// ASSERT: scan invalid compat version, supported compatible versions: [1.3]

main() {
    return 0
}
