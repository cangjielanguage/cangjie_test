// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: %n.old.cj %n.new.cj
// EXEC: %cpfile %n.old.cj callee.cj
// EXEC: %compiler -Woff all %noStackInfo %incrementalCompile %cmp_opt %optimization_level_2 callee.cj %f -o %output
// RUN-EXEC: %run %run_opt %output %run_args

// EXEC: %cpfile %n.new.cj callee.cj
// EXEC-PIPE-0: %compiler -Woff all %noStackInfo %incrementalCompile %cmp_opt %optimization_level_2 callee.cj %f -o %output 2>&1 && cat .cached/*.log | compare %f
// RUN-EXEC-1: %run %run_opt %output %run_args

func g(): Int64 { return f() }

main(): Int64 { return g() }

// ASSERT: scan 7default1fFl!1x=$$l: body
// ASSERT: scan incremental compilation triggered
// ASSERT: scan the changed decl after Spreading is:g in file global_param_2.cj
// ASSERT: scan incremental sema
