// Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// Intent: 验证兼容模式与 -p 包编译同时用于库和可执行文件

// LEVEL: 0

// Compat mode works with package compilation (`-p`) for both library and executable.
// DEPENDENCE: lib app
// EXEC: %compiler %cmp_opt --compat-version 1.3 %pkg_opt lib --output-type=staticlib -o ./
// EXEC: %compiler %cmp_opt --compat-version 1.3 %pkg_opt app liblib.a -o %output
// RUN-EXEC: %run %run_opt %output %run_args | compare %f
// ASSERT: scan 3
