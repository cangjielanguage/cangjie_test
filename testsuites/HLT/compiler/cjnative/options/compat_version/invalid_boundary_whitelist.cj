// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// Intent: 验证格式合法但不在白名单的边界版本被拒绝

// LEVEL: 0

// Boundary values that are syntactically valid but never in the whitelist.
// EXEC-PIPE-1: %compiler %cmp_opt --compat-version 0.0 %f -o %output 2>&1 | compare %f
// EXEC-PIPE-1: %compiler %cmp_opt --compat-version=99.99 %f -o %output 2>&1 | compare %f
// ASSERT: scan invalid compat version, supported compatible versions: [1.3]
// ASSERT: scan-not invalid value

main() {
    return 0
}
