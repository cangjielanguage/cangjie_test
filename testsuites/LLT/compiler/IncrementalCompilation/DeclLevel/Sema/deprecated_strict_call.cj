// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: %n.old.cj %n.new.cj %n.warning.cj
// EXEC: %cpfile %n.old.cj %n.src.cj
// EXEC: %compiler %incrementalCompile %cmp_opt %n.src.cj %f -o %output
// EXEC: %compiler %incrementalCompile %cmp_opt %n.src.cj %f -o %output
// EXEC: %cpfile %n.warning.cj %n.src.cj
// EXEC: %compiler %incrementalCompile %cmp_opt %n.src.cj %f -o %output
// EXEC: %cpfile %n.new.cj %n.src.cj
// EXEC-PIPE-1: %compiler %incrementalCompile %cmp_opt --diagnostic-format=noColor %n.src.cj %f -o %output 2>&1 | compare %f

package p538b
main() { println(foo()) }

// ASSERT: scan error: function 'foo' is deprecated
