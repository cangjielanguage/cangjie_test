// Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// Intent: 验证兼容模式连续编译复用兼容缓存

// LEVEL: 0

// Compiling twice in compat mode reuses the compat cache.
// EXEC: %compiler -V --experimental --incremental-compile --compat-version 1.3 %f -o %output
// EXEC: %rm %output
// EXEC-PIPE: %compiler -V --experimental --incremental-compile --compat-version 1.3 %f -o %output 2>&1 | compare %f
// ASSERT: regex-not third_party[/\\]llvm[/\\]bin[/\\]opt
// ASSERT: regex-not third_party[/\\]llvm[/\\]bin[/\\]llc

main() {
    return 0
}
