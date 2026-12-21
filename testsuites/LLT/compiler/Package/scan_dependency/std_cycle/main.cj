// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: src
// EXEC-PIPE-1: %compiler %cmp_opt %noColor %compile_lib_opt %pkg_opt src -o libmath.%middle 2>&1 | compare %f
// EXEC-PIPE-1: %compiler %noColor --scan-dependency -p src 2>&1 | compare %f
// ASSERT: scan error: packages std.math ->
// ASSERT: scan -> std.math are in circular dependencies.
