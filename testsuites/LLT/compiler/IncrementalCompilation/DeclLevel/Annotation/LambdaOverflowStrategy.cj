// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: %n.throwing.cj %n.wrapping.cj
// EXEC: %cpfile %n.throwing.cj main.cj
// EXEC: %compiler %incrementalCompile main.cj -o %output
// EXEC-1: %run %run_opt %output %run_args 2>&1
// EXEC: %cpfile %n.wrapping.cj main.cj
// EXEC: %compiler %incrementalCompile main.cj -o %output
// EXEC-PIPE-0: %run %run_opt %output %run_args | compare %f
// EXEC: %cpfile %n.throwing.cj main.cj
// EXEC: %compiler %incrementalCompile main.cj -o %output
// EXEC-1: %run %run_opt %output %run_args 2>&1

// ASSERT: scan -9223372036854775808
