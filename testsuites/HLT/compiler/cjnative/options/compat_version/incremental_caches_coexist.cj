// Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// Intent: 验证兼容构建后普通模式缓存仍保留，切回可复用

// LEVEL: 0

// The normal cache is kept after a compat build, so switching back reuses it.
// EXEC: %compiler -V --experimental --incremental-compile %f -o %output
// EXEC: %rm %output
// EXEC: %compiler -V --experimental --incremental-compile --compat-version 1.3 %f -o %output
// EXEC: %rm %output
// EXEC-PIPE: %compiler -V --experimental --incremental-compile %f -o %output 2>&1 | compare %f
// ASSERT: regex-not third_party[/\\]llvm[/\\]bin[/\\]opt
// ASSERT: regex-not third_party[/\\]llvm[/\\]bin[/\\]llc

main() {
    return 0
}
