// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// Intent: 验证其它选项非法值诊断不被兼容模式文案污染

// LEVEL: 0

// Other-option invalid diagnostics must not be polluted by compat mode.
// EXEC-PIPE-1: %compiler %cmp_opt --diagnostic-format=noColor --compat-version 1.3 --output-type unknown_type %f 2>&1 | compare %f
// ASSERT: scan invalid value: 'unknown_type'
// ASSERT: scan-not invalid compat version

main() {
    return 0
}
