// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// Intent: 验证前导零不符合 semver，01.03 必须被拒绝

// LEVEL: 0

// Semver forbids leading zeros; 01.03 must be rejected.
// EXEC-PIPE-1: %compiler %cmp_opt --diagnostic-format=noColor --compat-version 01.03 %f -o %output 2>&1 | compare %f
// ASSERT: scan invalid compat version, supported compatible versions: [1.3]

main() {
    return 0
}
