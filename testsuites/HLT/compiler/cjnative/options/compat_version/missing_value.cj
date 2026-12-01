// Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// Intent: 验证选项缺少取值时报错

// LEVEL: 0

// The option requires a value.
// EXEC-PIPE-1: %compiler %cmp_opt --diagnostic-format=noColor %f --compat-version 2>&1 | compare %f
// ASSERT: scan this Option needs a value: '--compat-version'

main() {
    return 0
}
