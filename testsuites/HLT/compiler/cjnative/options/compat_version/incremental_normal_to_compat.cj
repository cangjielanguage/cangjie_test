// Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// Intent: 验证兼容模式不复用普通模式产生的增量缓存

// LEVEL: 0

// Compat mode must not reuse the incremental cache produced in normal mode:
// switching to compat mode triggers a full compilation (opt/llc are invoked).
// EXEC: %compiler -V --experimental --incremental-compile %f -o %output
// EXEC: %rm %output
// EXEC-PIPE: %compiler -V --experimental --incremental-compile --compat-version 1.3 %f -o %output 2>&1 | compare %f
// ASSERT: regex third_party[/\\]llvm[/\\]bin[/\\]opt
// ASSERT: regex third_party[/\\]llvm[/\\]bin[/\\]llc

main() {
    return 0
}
