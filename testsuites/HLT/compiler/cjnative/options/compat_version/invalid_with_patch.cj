// Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// Intent: 验证只接受 major.minor，patch 段被拒绝

// LEVEL: 0

// Only `major.minor` is accepted, a patch number is rejected.
// EXEC-PIPE-1: %compiler %cmp_opt --diagnostic-format=noColor %f --compat-version 1.3.0 -o %output 2>&1 | compare %f
// ASSERT: scan invalid compat version, supported compatible versions: [1.3]

main() {
    return 0
}
