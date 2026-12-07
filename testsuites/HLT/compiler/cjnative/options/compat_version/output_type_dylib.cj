// Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// Intent: 验证兼容模式与 --output-type=dylib 组合

// LEVEL: 0

// Compat mode works together with `--output-type=dylib`.
// EXEC-PIPE: %compiler %cmp_opt -Woff unused --compat-version 1.3 --output-type=dylib %f -o lib%n.%dylib_suffix 2>&1 | compare %f
// ASSERT: scan-not error
// EXEC: test -s lib%n.%dylib_suffix
// EXEC: nm -g lib%n.%dylib_suffix | grep -q foo

public func foo(): Int64 {
    return 1
}
