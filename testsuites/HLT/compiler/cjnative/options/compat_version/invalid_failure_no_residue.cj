// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// Intent: 验证非法兼容值按白名单文案失败

// LEVEL: 0

// An invalid compat value must fail with the whitelist diagnostic.
// EXEC-PIPE-1: %compiler %cmp_opt --diagnostic-format=noColor --compat-version 1.2 %n.cj -o %output 2>&1 | compare %f
// ASSERT: scan invalid compat version, supported compatible versions: [1.3]

main() {
    return 0
}
