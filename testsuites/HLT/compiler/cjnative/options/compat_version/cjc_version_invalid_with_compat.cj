// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// Intent: 验证兼容模式下非法 cjc_version 字面量仍保持原有格式诊断

// LEVEL: 0

// Invalid cjc_version literal must keep its original diagnostic under compat mode.
// ERRCHECK:%compiler %cmp_opt --diagnostic-format=noColor --compat-version 1.3 %n.cj -o %output
// ASSERT: scan cjc version's format should be 'xx.xx.xx'

@When[cjc_version >= "1.2"]
main() {
    return 0
}
