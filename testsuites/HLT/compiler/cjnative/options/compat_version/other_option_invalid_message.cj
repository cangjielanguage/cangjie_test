// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// Intent: 验证兼容模式文案不泄漏到其它选项诊断

// LEVEL: 0

// The compatibility message must not leak into other options' diagnostics.
// EXEC-PIPE-1: %compiler %cmp_opt --diagnostic-format=noColor --output-type unknown_type %f 2>&1 | compare %f
// ASSERT: scan invalid value: 'unknown_type'
// ASSERT: scan-not compat

main() {
    return 0
}
