// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: defs.cj initial.cj changed.cj
// EXEC: %compiler -O0 %incrementalCompile %compile_lib_opt defs.cj initial.cj -o libpc.%middle
// EXEC: %rmfile initial.cj
// EXEC: %move changed.cj initial.cj
// EXEC-PIPE-1: %compiler %noColor -O0 %incrementalCompile %compile_lib_opt defs.cj initial.cj -o libpc.%middle 2>&1 | compare %f
// ASSERT: scan error: recursive constructor calling detected
