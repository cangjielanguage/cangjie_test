// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: %n.old.cj %n.new.cj %n.derived.cj %n.caller.old.cj %n.caller.new.cj
// EXEC: %cpfile %n.old.cj %n.src.cj
// EXEC: %cpfile %n.caller.old.cj %n.caller.cj
// EXEC: %compiler %incrementalCompile %cmp_opt %n.src.cj %n.derived.cj %n.caller.cj -o %output
// EXEC: %cpfile %n.new.cj %n.src.cj
// EXEC: %cpfile %n.caller.new.cj %n.caller.cj
// EXEC: %compiler %incrementalCompile %cmp_opt %n.src.cj %n.derived.cj %n.caller.cj -o %output
// EXEC: %run %run_opt %output %run_args | compare %f

// ASSERT: scan hello:world:1:2:99:3
