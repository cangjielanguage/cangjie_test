// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: %n.old.cj %n.new.cj %n.match.cj %n.caller.old.cj %n.caller.new.cj
// EXEC: %cpfile %n.old.cj %n.src.cj
// EXEC: %cpfile %n.caller.old.cj %n.caller.cj
// EXEC: %compiler %incrementalCompile %cmp_opt %n.src.cj %n.match.cj %n.caller.cj -o %output
// EXEC: %cpfile %n.new.cj %n.src.cj
// EXEC: %cpfile %n.caller.new.cj %n.caller.cj
// EXEC-PIPE-1: %compiler %incrementalCompile %cmp_opt --diagnostic-format=noColor %n.src.cj %n.match.cj %n.caller.cj -o %output 2>&1 | compare %f

// ASSERT: scan error: non-exhaustive patterns
// ASSERT: scan Class-Sub2 is not covered
