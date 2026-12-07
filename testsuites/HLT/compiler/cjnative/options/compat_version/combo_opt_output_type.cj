// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// Intent: 验证兼容模式与 -O2、staticlib 输出组合可用

// LEVEL: 0

// Compatibility mode with -O2 and staticlib output together.
// EXEC-PIPE: %compiler %cmp_opt -Woff unused --compat-version 1.3 -O2 --output-type=staticlib %f -o lib%n.a 2>&1 | compare %f
// ASSERT: scan-not error

func foo(): Int64 {
    return 1
}
