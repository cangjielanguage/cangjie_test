// Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// Intent: 验证兼容模式与 --output-type=staticlib 组合

// LEVEL: 0

// Compat mode works together with `--output-type=staticlib`.
// EXEC-PIPE: %compiler %cmp_opt -Woff unused --compat-version 1.3 --output-type=staticlib %f -o lib%n.a 2>&1 | compare %f
// ASSERT: scan-not error
// EXEC: test -s lib%n.a
// EXEC: nm -g lib%n.a | grep -q foo
// EXEC: ar t lib%n.a | grep -q .

public func foo(): Int64 {
    return 1
}
