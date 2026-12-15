// DEPENDENCE: %n.old.cj %n.new.cj
// EXEC-PIPE-1: %compiler %local %incrementalCompile %cmp_opt %n.old.cj -o %output 2>&1 | compare %f
// EXEC-PIPE-1: %compiler %local %incrementalCompile %cmp_opt %n.new.cj -o %output 2>&1 | compare %f
// ASSERT: scan --enable-local-mode and --incremental-compile cannot be used together

// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.
